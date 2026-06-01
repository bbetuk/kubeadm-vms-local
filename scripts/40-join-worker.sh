#!/usr/bin/env bash
set -euxo pipefail

echo "=== 40-join-worker.sh: joining worker node to cluster ==="

CONTROL_PLANE_HOST="control-plane"
JOIN_COMMAND_FILE="/tmp/join-command.sh"
SSH_KEY="/tmp/lab-keys/id_rsa"

NODE_NAME="$(hostname -s)"

case "${NODE_NAME}" in
  worker1)
    NODE_IP="192.168.56.11"
    ;;
  worker2)
    NODE_IP="192.168.56.12"
    ;;
  *)
    echo "Unknown worker hostname: ${NODE_NAME}"
    exit 1
    ;;
esac

# Prevent rerunning kubeadm join
if [ -f /etc/kubernetes/kubelet.conf ]; then
  echo "Worker already joined to cluster. Skipping."
  exit 0
fi

# Copy join command from control-plane
scp \
  -i "${SSH_KEY}" \
  -o StrictHostKeyChecking=no \
  -o UserKnownHostsFile=/dev/null \
  "vagrant@${CONTROL_PLANE_HOST}:/home/vagrant/join-command.sh" \
  "${JOIN_COMMAND_FILE}"

chmod +x "${JOIN_COMMAND_FILE}"

# Join worker to cluster using the host-only network as the Kubernetes node IP
bash "${JOIN_COMMAND_FILE}" \
  --node-name "${NODE_NAME}" \
  --node-ip "${NODE_IP}"

echo "=== Worker joined to cluster as ${NODE_NAME} with node IP ${NODE_IP} ==="