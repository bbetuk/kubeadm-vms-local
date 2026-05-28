#!/usr/bin/env bash
set -euxo pipefail

mkdir -p ../keys

ssh-keygen -t rsa -b 4096 \
  -f ../keys/id_rsa \
  -N "" \
  -C "kubeadm-vms-local"