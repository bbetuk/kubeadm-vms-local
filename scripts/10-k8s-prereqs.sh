#!/usr/bin/env bash
set -euxo pipefail

echo "=== 10-k8s-prereqs.sh: Kubernetes prerequisites ==="

# Disable swap
swapoff -a
sed -i '/ swap / s/^/#/' /etc/fstab

# Kernel modules
modprobe overlay
modprobe br_netfilter

cat >/etc/modules-load.d/k8s.conf <<EOF
overlay
br_netfilter
EOF

# Required sysctl settings
cat >/etc/sysctl.d/k8s.conf <<EOF
net.bridge.bridge-nf-call-iptables = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward = 1
EOF

sysctl --system

echo "=== 10-k8s-prereqs.sh complete ==="