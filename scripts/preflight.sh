#!/usr/bin/env bash
set -euo pipefail

for cmd in kubectl helm minikube aws nginx; do
  if command -v "$cmd" >/dev/null 2>&1; then
    printf '%-10s %s\n' "$cmd" "$(command -v "$cmd")"
  else
    printf '%-10s MISSING\n' "$cmd"
  fi
done

echo
echo "Minikube status:"
minikube status || true

echo
echo "Kubernetes nodes:"
kubectl get nodes -o wide

echo
echo "Vault resources:"
kubectl get pods,svc,pvc -n vault
