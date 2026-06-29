# Multi-Cloud Kubernetes with Terraform

> One command to provision production-shaped Kubernetes clusters on AWS, GCP, and Azure.

[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.6-7B42BC?style=flat-square&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![AWS EKS](https://img.shields.io/badge/AWS-EKS-FF9900?style=flat-square&logo=amazoneks&logoColor=white)](https://aws.amazon.com/eks/)
[![GCP GKE](https://img.shields.io/badge/GCP-GKE-4285F4?style=flat-square&logo=googlecloud&logoColor=white)](https://cloud.google.com/kubernetes-engine)
[![Azure AKS](https://img.shields.io/badge/Azure-AKS-0078D4?style=flat-square&logo=microsoftazure&logoColor=white)](https://azure.microsoft.com/products/kubernetes-service)
[![Helm](https://img.shields.io/badge/Helm-3-0F1689?style=flat-square&logo=helm&logoColor=white)](https://helm.sh/)
[![CI](https://img.shields.io/github/actions/workflow/status/suryaanandan1995-dotcom/multi-cloud-k8s-terraform/ci.yml?branch=main&label=CI&style=flat-square)](https://github.com/suryaanandan1995-dotcom/multi-cloud-k8s-terraform/actions)
[![License: MIT](https://img.shields.io/badge/License-MIT-green?style=flat-square)](LICENSE)

## Overview

This repository provisions managed Kubernetes clusters across the three major
clouds — Amazon EKS, Google GKE, and Azure AKS — from a single Terraform
codebase. Each cloud is a self-contained module, and a `dev` environment wires
them together behind feature flags so you can stand up one, two, or all three
clusters with the same `make apply`. A light Helm bootstrap then layers a
consistent set of add-ons on top of every cluster.

## The Problem It Solves

Teams that operate on more than one cloud usually end up with three separate
toolchains, three sets of console clicks, and three subtly different cluster
configurations that drift over time.

- **Inconsistent clusters.** Hand-built EKS/GKE/AKS clusters diverge in
  versions, networking, and node sizing. Here every cluster is defined as code
  with shared variables and the same Kubernetes version input.
- **Slow, manual setup.** Spinning up a cluster by hand is error-prone and
  hard to reproduce. `make apply` does it in one command.
- **All-or-nothing tooling.** Feature flags (`enable_aws` / `enable_gcp` /
  `enable_azure`) let you pick exactly which clouds to provision without
  editing the module wiring.
- **Cloud-specific app manifests.** A common Helm baseline (ingress-nginx,
  metrics-server) makes workloads portable across clouds.

## Architecture

![Architecture](docs/architecture.png)

A single Terraform root module (`environments/dev`) consumes three reusable
cloud modules. Feature flags decide which providers are activated; each module
builds its own network, IAM/identity, control plane, and autoscaling node
pool. Once clusters exist, Helm applies a shared add-on baseline so every
cluster looks the same to application teams.

> The editable diagram source lives at [`docs/architecture.drawio`](docs/architecture.drawio)
> (open it at [app.diagrams.net](https://app.diagrams.net)).

## Tech Stack

| Layer            | Technology                                  |
| ---------------- | ------------------------------------------- |
| IaC              | Terraform (>= 1.6)                          |
| AWS cluster      | Amazon EKS (`aws_eks_cluster` + node group) |
| GCP cluster      | Google GKE (`google_container_cluster`)     |
| Azure cluster    | Azure AKS (`azurerm_kubernetes_cluster`)    |
| Cluster add-ons  | Helm (metrics-server, ingress-nginx)        |
| CI               | GitHub Actions (fmt, validate, tflint)      |
| Automation       | Make                                        |

## Repository Structure

```
multi-cloud-k8s-terraform/
├── modules/
│   ├── aws/                  # EKS: VPC, IAM, control plane, node group
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── versions.tf
│   ├── gcp/                  # GKE: VPC-native cluster + node pool
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── versions.tf
│   └── azure/                # AKS: resource group + cluster
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       └── versions.tf
├── environments/
│   └── dev/                  # Wires the 3 modules behind feature flags
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       ├── versions.tf
│       ├── backend.tf        # Remote state options (commented)
│       └── terraform.tfvars.example
├── helm/                     # Shared cluster bootstrap (Helm values)
│   ├── README.md
│   ├── values-metrics-server.yaml
│   └── values-ingress-nginx.yaml
├── docs/
│   └── architecture.drawio   # Editable architecture diagram
├── .github/workflows/ci.yml  # fmt + validate + tflint
├── Makefile                  # init / plan / apply / destroy / fmt / validate
├── .gitignore
├── LICENSE
└── README.md
```

## Prerequisites

| Tool      | Version    | Notes                                  |
| --------- | ---------- | -------------------------------------- |
| Terraform | >= 1.6     | Core IaC engine                        |
| AWS CLI   | >= 2.x     | Credentials + `update-kubeconfig`      |
| gcloud    | latest     | GCP auth + `get-credentials`           |
| Azure CLI | >= 2.50    | Azure auth + `aks get-credentials`     |
| kubectl   | >= 1.28    | Talk to the clusters                   |
| helm      | >= 3.12    | Install the add-on baseline            |
| make      | any        | Runs the wrapper targets               |

Authenticate to whichever clouds you enable (`aws configure`,
`gcloud auth application-default login`, `az login`).

## Quickstart

```bash
# 1. Configure credentials for the clouds you intend to use
aws configure                                   # AWS
gcloud auth application-default login           # GCP
az login                                        # Azure

# 2. Pick your clouds
cd environments/dev
cp terraform.tfvars.example terraform.tfvars
#   edit terraform.tfvars: set enable_aws/enable_gcp/enable_azure + gcp_project_id

# 3. Provision (run from the repo root)
cd ../..
make init
make plan
make apply

# 4. Point kubectl at a cluster (Terraform prints the exact command per cloud)
terraform -chdir=environments/dev output aws_kubeconfig_command
aws eks update-kubeconfig --region us-east-1 --name dev-k8s-aws
kubectl get nodes

# 5. (Optional) install the shared Helm baseline
#    see helm/README.md
```

Tear everything down with `make destroy`.

## CI/CD

`.github/workflows/ci.yml` runs on every push and pull request to `main`:

- **fmt** — `terraform fmt -check -recursive` enforces canonical formatting.
- **validate** — a matrix runs `terraform init -backend=false` +
  `terraform validate` for each module and `environments/dev`.
- **tflint** — recursive lint pass for provider/best-practice issues.

The workflow declares `permissions: contents: read` and uses no cloud
credentials, so it is safe to run on forks and PRs.

## Roadmap

- Add `staging` and `prod` environments with remote state pre-wired.
- Manage the Helm baseline via the Terraform `helm` provider for true
  single-command bootstrap.
- Add OIDC-based keyless auth for CI (no long-lived cloud keys).
- Optional add-ons: cluster-autoscaler, external-dns, cert-manager.

## License

Released under the [MIT License](LICENSE). Copyright (c) 2026 Surya.

## Author

**Surya** — DevSecOps + AI Infrastructure Engineer
Email: suryaanandan1995@gmail.com
LinkedIn: https://www.linkedin.com/in/surya-devsecops/
