#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="${NAMESPACE:-vault}"

echo "== Vault pods =="
kubectl get pods -n "$NAMESPACE" -o wide

echo
echo "== Vault services =="
kubectl get svc -n "$NAMESPACE"

echo
echo "== Vault PVCs =="
kubectl get pvc -n "$NAMESPACE"

echo
echo "== Vault status on each pod =="
for pod in vault-0 vault-1 vault-2; do
  echo "--- $pod ---"
  kubectl exec "$pod" -n "$NAMESPACE" -- vault status || true
done

echo
echo "== Raft peers (queried through vault-0) =="
kubectl exec vault-0 -n "$NAMESPACE" -- vault operator raft list-peers || true
