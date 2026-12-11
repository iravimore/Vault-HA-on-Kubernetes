# Policy used as a starting point for a dedicated snapshot identity.
# The lab's periodic token could not successfully renew itself (HTTP 403),
# so unattended backup must not be considered operational yet.
path "sys/storage/raft/snapshot" {
  capabilities = ["read"]
}
