#!/usr/bin/env bash
set -euxo pipefail

echo "=== 50-install-cni.sh: installing Calico CNI ==="

export KUBECONFIG=/etc/kubernetes/admin.conf

CALICO_VERSION="v3.30.3"

kubectl apply -f "https://raw.githubusercontent.com/projectcalico/calico/${CALICO_VERSION}/manifests/calico.yaml"

echo "=== Waiting for Calico pods to become ready ==="

kubectl wait --for=condition=Ready pods \
  -l k8s-app=calico-node \
  -n kube-system \
  --timeout=300s

kubectl wait --for=condition=Ready pods \
  -l k8s-app=calico-kube-controllers \
  -n kube-system \
  --timeout=300s

echo "=== 50-install-cni.sh complete ==="