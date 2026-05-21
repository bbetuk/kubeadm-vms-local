#!/usr/bin/env bash
set -euxo pipefail

echo "=== 30-init-control-plane.sh: initializing Kubernetes control plane ==="

CONTROL_PLANE_IP="192.168.56.10"
POD_CIDR="192.168.0.0/16"

# Prevent rerunning kubeadm init
if [ -f /etc/kubernetes/admin.conf ]; then
  echo "Control plane already initialized. Skipping."
  exit 0
fi

# Initialize Kubernetes control plane
kubeadm init \
  --apiserver-advertise-address="${CONTROL_PLANE_IP}" \
  --pod-network-cidr="${POD_CIDR}"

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