#!/usr/bin/env bash
# Example KV v2 read using the Vault HTTP API.
# Run only after obtaining a short-lived token through your chosen auth method.
set -euo pipefail

: "${VAULT_ADDR:?Set VAULT_ADDR}"
: "${VAULT_TOKEN:?Authenticate first and set VAULT_TOKEN securely}"

curl --fail --silent --show-error \
  -H "X-Vault-Token: ${VAULT_TOKEN}" \
  "${VAULT_ADDR%/}/v1/secret/data/demo/app"
