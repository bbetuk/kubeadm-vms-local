#!/usr/bin/env bash
set -euxo pipefail

echo "=== 30-init-control-plane.sh: initializing Kubernetes control plane ==="

CONTROL_PLANE_IP="192.168.56.10"
POD_CIDR="10.244.0.0/16"

# Prevent rerunning kubeadm init
if [ -f /etc/kubernetes/admin.conf ]; then
  echo "Control plane already initialized. Skipping."
  exit 0
fi

# Generate kubeadm config so both the API server and kubelet use the host-only IP
cat >/tmp/kubeadm-init.yaml <<EOF
apiVersion: kubeadm.k8s.io/v1beta4
kind: InitConfiguration
localAPIEndpoint:
  advertiseAddress: ${CONTROL_PLANE_IP}
  bindPort: 6443
nodeRegistration:
  kubeletExtraArgs:
    - name: node-ip
      value: ${CONTROL_PLANE_IP}
---
apiVersion: kubeadm.k8s.io/v1beta4
kind: ClusterConfiguration
networking:
  podSubnet: ${POD_CIDR}
EOF

# Initialize Kubernetes control plane
kubeadm init --config /tmp/kubeadm-init.yaml

# Configure kubectl for the vagrant user
mkdir -p /home/vagrant/.kube
cp /etc/kubernetes/admin.conf /home/vagrant/.kube/config
chown -R vagrant:vagrant /home/vagrant/.kube

# Generate reusable worker join command
kubeadm token create --print-join-command > /home/vagrant/join-command.sh
chmod +x /home/vagrant/join-command.sh
chown vagrant:vagrant /home/vagrant/join-command.sh

echo "=== Control plane initialized ==="
echo "kubectl config saved to /home/vagrant/.kube/config"
echo "Join command saved to /home/vagrant/join-command.sh"