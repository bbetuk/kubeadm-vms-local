#!/usr/bin/env bash
set -euxo pipefail

echo "=== 00-common.sh: common VM setup ==="

KUBERNETES_VERSION="v1.34"
CRIO_VERSION="v1.34"

# Local console login fallback
echo "vagrant:vagrant" | chpasswd

# Fix known OpenSSH/OpenSSL mismatch on some Rocky boxes
dnf update -y openssh-server openssh-clients openssl openssl-libs

# Enable password SSH auth for lab convenience
sed -i 's/^#PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config
sed -i 's/^PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config

systemctl restart sshd

# Disable firewall for local demo lab simplicity
systemctl disable --now firewalld || true

# Install EPEL
dnf install -y epel-release

# Basic tools
dnf install -y \
  git \
  vim \
  curl \
  wget \
  jq \
  bash-completion \
  tar

# Install shared lab SSH public key
mkdir -p /home/vagrant/.ssh
touch /home/vagrant/.ssh/authorized_keys

grep -qxF "$(cat /tmp/lab-keys/id_rsa.pub)" /home/vagrant/.ssh/authorized_keys || \
  cat /tmp/lab-keys/id_rsa.pub >> /home/vagrant/.ssh/authorized_keys

chown -R vagrant:vagrant /home/vagrant/.ssh

chmod 700 /home/vagrant/.ssh
chmod 600 /home/vagrant/.ssh/authorized_keys

# Kubernetes repo
cat >/etc/yum.repos.d/kubernetes.repo <<EOF
[kubernetes]
name=Kubernetes
baseurl=https://pkgs.k8s.io/core:/stable:/${KUBERNETES_VERSION}/rpm/
enabled=1
gpgcheck=1
gpgkey=https://pkgs.k8s.io/core:/stable:/${KUBERNETES_VERSION}/rpm/repodata/repomd.xml.key
EOF

# CRI-O repo
cat >/etc/yum.repos.d/cri-o.repo <<EOF
[cri-o]
name=CRI-O
baseurl=https://download.opensuse.org/repositories/isv:/cri-o:/stable:/${CRIO_VERSION}/rpm/
enabled=1
gpgcheck=1
gpgkey=https://download.opensuse.org/repositories/isv:/cri-o:/stable:/${CRIO_VERSION}/rpm/repodata/repomd.xml.key
EOF

# Refresh repo metadata
dnf clean all
dnf makecache

# Hosts file entries
grep -q "control-plane" /etc/hosts || cat >>/etc/hosts <<EOF
192.168.56.10 control-plane
192.168.56.11 worker1
192.168.56.12 worker2
192.168.56.20 tools
EOF

echo "=== 00-common.sh complete ==="