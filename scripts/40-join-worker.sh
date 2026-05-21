#!/usr/bin/env bash
#!/usr/bin/env bash
set -euxo pipefail

echo "=== 40-join-worker.sh: joining worker node to cluster ==="

CONTROL_PLANE_HOST="control-plane"
JOIN_COMMAND_FILE="/tmp/join-command.sh"
SSH_KEY="/tmp/lab-keys/lab_rsa"

# Prevent rerunning kubeadm join
if [ -f /etc/kubernetes/kubelet.conf ]; then
  echo "Worker already joined to cluster. Skipping."
  exit 0
fi

# Copy join command from control-plane
scp \
  -i ${SSH_KEY} \
  -o StrictHostKeyChecking=no \
  -o UserKnownHostsFile=/dev/null \
  vagrant@${CONTROL_PLANE_HOST}:/home/vagrant/join-command.sh \
  ${JOIN_COMMAND_FILE}

chmod +x ${JOIN_COMMAND_FILE}

# Join worker to cluster
bash ${JOIN_COMMAND_FILE}

echo "=== Worker joined to cluster ==="