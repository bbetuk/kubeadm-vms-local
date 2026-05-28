#!/usr/bin/env bash
set -euxo pipefail

echo "=== 95-configure-kubectl.sh: configuring kubectl on tools VM ==="

CONTROL_PLANE_HOST="control-plane"
SSH_KEY="/tmp/lab-keys/id_rsa"

# Configure kubectl access
mkdir -p /home/vagrant/.kube

scp \
  -i ${SSH_KEY} \
  -o StrictHostKeyChecking=no \
  -o UserKnownHostsFile=/dev/null \
  vagrant@${CONTROL_PLANE_HOST}:/home/vagrant/.kube/config \
  /home/vagrant/.kube/config

chown -R vagrant:vagrant /home/vagrant/.kube

chmod 700 /home/vagrant/.kube
chmod 600 /home/vagrant/.kube/config

# Copy shared lab SSH private key for GitHub and admin access
mkdir -p /home/vagrant/.ssh

cp /tmp/lab-keys/id_rsa /home/vagrant/.ssh/id_rsa

chown -R vagrant:vagrant /home/vagrant/.ssh

chmod 700 /home/vagrant/.ssh
chmod 600 /home/vagrant/.ssh/id_rsa

echo "=== kubectl configured ==="