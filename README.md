# HashiCorp Vault HA on Kubernetes

This repository is the code and documentation for a Vault learning lab I built on an Ubuntu AWS EC2 instance.

I wanted to understand how Vault stores secrets, how multiple Vault pods work together, how an application running in Kubernetes can authenticate to Vault, and how a Raft snapshot can be backed up to Amazon S3.

This is a record of what I actually configured and tested, with reusable versions of the configuration files. It is not a one-click production installer.

## What I built

- A three-node Minikube cluster running on one Ubuntu EC2 host.
- HashiCorp Vault deployed with Helm using Integrated Raft storage.
- Three Vault server pods with persistent volumes.
- Nginx on the EC2 host as an HTTPS reverse proxy.
- KV v2 secrets engine and an ACL policy for read-only access.
- Kubernetes authentication for a test workload using a projected ServiceAccount token.
- A GitHub JWT auth method and role configured in Vault (the GitHub Actions workflow was not tested end to end).
- A manual Raft snapshot uploaded to a private S3 bucket using the EC2 instance role.

## Architecture

<img width="1752" height="897" alt="image" src="https://github.com/user-attachments/assets/9b747eb3-c1e9-4f3b-921d-a32abe76a1de" />


## Technology stack

| Area | Technology |
|---|---|
| Cloud host | AWS EC2, Ubuntu |
| Container orchestration | Kubernetes with Minikube |
| Deployment | Helm |
| Secrets management | HashiCorp Vault |
| Storage | Integrated Raft and Kubernetes PVCs |
| Reverse proxy | Nginx |
| Transport security | HTTPS/TLS at Nginx |
| Workload authentication | Vault Kubernetes auth |
| External auth setup | Vault JWT auth for GitHub Actions |
| Backup destination | Amazon S3 |
| Cloud permissions | AWS IAM instance profile |

## Repository layout

```text
.
├── README.md
├── helm/
│   └── vault-values.yaml
├── nginx/
│   └── vault.conf.example
├── kubernetes/
│   └── vault-client.yaml
├── policies/
│   ├── demo-readonly.hcl
│   └── raft-snapshot.hcl
├── scripts/
│   ├── preflight.sh
│   ├── check-vault.sh
│   └── snapshot-to-s3.sh
├── systemd/
│   ├── vault-snapshot.service.example
│   └── vault-snapshot.timer.example
├── docs/
│   ├── 01-installation.md
│   ├── 02-vault-configuration.md
│   ├── 03-kubernetes-auth-test.md
│   ├── 04-nginx-and-tls.md
│   ├── 05-manual-s3-backup.md
│   ├── 06-troubleshooting.md
│   └── PROJECT-STATUS.md
└── examples/
    └── vault-kv-v2-api.sh
```

## Lab environment

The lab used these values. The Kubernetes node IPs are specific to the Minikube profile and can change if the cluster is recreated.

| Item | Value used in the lab |
|---|---|
| EC2 public endpoint | `13.206.218.166` |
| EC2 private IP | `172.31.40.42` |
| Minikube control-plane | `192.168.49.2` |
| Minikube worker 1 | `192.168.49.3` |
| Minikube worker 2 | `192.168.49.4` |
| Kubernetes namespace | `vault` |
| Vault chart version | `0.35.0` |
| Vault image version | `2.2.2` |
| Vault NodePorts | `30200` active, `30201` standby, `30202` general |
| StorageClass | `vault-storage` |
| S3 region | `ap-south-1` |

The configuration files use placeholders where a public address or certificate path needs to be supplied. Do not assume Minikube IPs will remain the same after rebuilding the cluster.


## Security notes

No Vault root token, unseal keys, Vault client tokens, Docker Hub token, AWS credentials, TLS private key, or real application secrets are included in this repository.

Use an EC2 IAM instance profile for AWS access. Keep the S3 bucket private. Restrict inbound access to the Vault UI/API to trusted IPs. Do not commit `.env` files, key files, or local state.

## Useful official documentation

- [Vault documentation](https://developer.hashicorp.com/vault/docs)
- [Vault Helm chart](https://developer.hashicorp.com/vault/docs/platform/k8s/helm)
- [Integrated Storage / Raft](https://developer.hashicorp.com/vault/docs/configuration/storage/raft)
- [Kubernetes auth method](https://developer.hashicorp.com/vault/docs/auth/kubernetes)
- [Raft snapshot API](https://developer.hashicorp.com/vault/api-docs/system/storage/raft)
- [AWS S3 documentation](https://docs.aws.amazon.com/AmazonS3/latest/userguide/Welcome.html)
