#!/usr/bin/env bash
# Manual snapshot workflow based on the steps tested in the lab:
# Vault CLI inside the vault-0 pod -> kubectl cp to EC2 -> AWS CLI to S3.
#
# Requirements:
# - kubectl context points to the intended cluster
# - AWS CLI uses an EC2 IAM instance profile (no static keys in this script)
# - VAULT_TOKEN_FILE contains a dedicated token with snapshot read permission
# - The token is not a root token
#
# This script is a reusable implementation of the manual workflow. It has not
# been validated as an unattended scheduled job. Token renewal in the lab
# returned HTTP 403.
set -euo pipefail
umask 077

NAMESPACE="${NAMESPACE:-vault}"
POD="${POD:-vault-0}"
S3_BUCKET="${S3_BUCKET:?Set S3_BUCKET to your private bucket name}"
AWS_REGION="${AWS_REGION:-ap-south-1}"
VAULT_TOKEN_FILE="${VAULT_TOKEN_FILE:?Set VAULT_TOKEN_FILE to a protected token file}"

[[ -s "$VAULT_TOKEN_FILE" ]] || { echo "Vault token file is missing or empty" >&2; exit 1; }
command -v kubectl >/dev/null
command -v aws >/dev/null

STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
POD_FILE="/tmp/vault-${STAMP}.snap"
LOCAL_FILE="${PWD}/vault-${STAMP}.snap"
TOKEN="$(<"$VAULT_TOKEN_FILE")"
trap 'unset TOKEN' EXIT

echo "Requesting a Raft snapshot through the Vault CLI in ${POD}..."
printf '%s' "$TOKEN" | kubectl exec -i "$POD" -n "$NAMESPACE" -- sh -c '
  umask 077
  IFS= read -r VAULT_TOKEN
  export VAULT_TOKEN
  export VAULT_ADDR=http://vault-active.vault.svc.cluster.local:8200
  vault operator raft snapshot save "'"$POD_FILE"'"
  unset VAULT_TOKEN
'

echo "Copying snapshot from pod to EC2 host..."
kubectl cp "${NAMESPACE}/${POD}:${POD_FILE}" "$LOCAL_FILE"

if [[ ! -s "$LOCAL_FILE" ]]; then
  echo "Snapshot file missing or empty" >&2
  exit 1
fi

echo "Uploading to private S3 bucket..."
S3_KEY="vault-snapshots/$(basename "$LOCAL_FILE")"
aws s3 cp "$LOCAL_FILE" "s3://${S3_BUCKET}/${S3_KEY}" \
  --region "$AWS_REGION" \
  --sse AES256

echo "Verifying uploaded object metadata..."
aws s3api head-object \
  --bucket "$S3_BUCKET" \
  --key "$S3_KEY" \
  --region "$AWS_REGION" \
  --query '{ContentLength:ContentLength,ServerSideEncryption:ServerSideEncryption,VersionId:VersionId}'

echo "Removing temporary snapshot files..."
kubectl exec "$POD" -n "$NAMESPACE" -- rm -f "$POD_FILE"
rm -f "$LOCAL_FILE"
echo "Snapshot upload completed: s3://${S3_BUCKET}/${S3_KEY}"
