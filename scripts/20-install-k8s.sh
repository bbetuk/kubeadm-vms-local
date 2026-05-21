#!/usr/bin/env bash
set -euxo pipefail

echo "=== 20-install-k8s.sh: installing Kubernetes packages ==="

dnf install -y \
  container-selinux \
  cri-o \
  kubelet \
  kubeadm \
  kubectl

systemctl enable --now crio
systemctl enable kubelet

echo "=== Installed versions ==="
kubeadm version
kubectl version --client
crio --version

echo "=== 20-install-k8s.sh complete ==="