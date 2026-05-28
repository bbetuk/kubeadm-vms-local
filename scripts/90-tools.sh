#!/usr/bin/env bash
set -euxo pipefail

export PATH="/usr/local/bin:/usr/bin:/usr/sbin:/bin:/sbin"

echo "=== 90-tools.sh: tools workstation setup ==="

dnf install -y \
  kubectl \
  git \
  vim \
  curl \
  wget \
  jq \
  bash-completion

if ! command -v helm >/dev/null 2>&1; then
  curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
fi

grep -q "kubectl completion bash" /home/vagrant/.bashrc || cat >> /home/vagrant/.bashrc <<'EOF'

# kubectl completion
source <(kubectl completion bash)

# kubectl alias
alias k=kubectl
EOF

# Restore ownership after root provisioning modified .bashrc
chown vagrant:vagrant /home/vagrant/.bashrc

# Make bridged network helper executable
chmod +x /home/vagrant/prefer-bridged-network.sh

echo "=== 90-tools.sh complete ==="