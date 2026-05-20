# Terraform Enterprise on AWS EKS using Terraform Stacks

This repository is a GitHub-ready reference implementation for deploying **Terraform Enterprise (TFE)** on **AWS EKS** using the **Terraform Stacks** component model.

It demonstrates how to split the platform into independently managed Stack components:

```text
network  →  eks  →  storage  →  tfe_app
```

The goal is to avoid traditional glue code such as `terraform_remote_state`, run-trigger chains, and CI/CD sequencing scripts by using Terraform Stack component dependencies.

> **Important:** Terraform Stacks are managed through HCP Terraform / Terraform Enterprise Stack workflows. This repository is designed to be connected to a Stack-enabled HCP Terraform or Terraform Enterprise project.

---

## What this repo deploys

| Component | Purpose |
|---|---|
| `network` | VPC, public/private subnets, NAT gateways, EKS-ready tags |
| `eks` | EKS cluster, managed node group, OIDC provider, cluster outputs |
| `storage` | S3 bucket, RDS PostgreSQL, ElastiCache Redis, security groups |
| `tfe_app` | Kubernetes namespace, image pull secret, TFE secrets, Helm release |

---

## User inputs

The deployment is driven by Stack deployment inputs:

| Input | Description |
|---|---|
| `aws_region` | AWS region, for example `ap-south-1` |
| `tfe_version` | Terraform Enterprise application version, for example `v202507-1` or `2.0.x` style image tag when applicable |
| `terraform_version_constraint` | Terraform CLI version constraint used by the repo, for example `>= 1.15.0` |
| `tfe_license` | Terraform Enterprise license content, sensitive |
| `tfe_hostname` | DNS hostname for TFE |
| `tfe_encryption_password` | TFE encryption password, sensitive |
| `registry_password` | Password/license token for `images.releases.hashicorp.com`, sensitive |

AWS credentials should not be hardcoded. Use one of the following:

```bash
export AWS_ACCESS_KEY_ID="..."
export AWS_SECRET_ACCESS_KEY="..."
export AWS_SESSION_TOKEN="..." # optional
```

Or use an HCP Terraform / Terraform Enterprise variable set or dynamic provider credentials.

---

## Official requirement defaults used here

This reference uses conservative defaults aligned with current HashiCorp documentation:

| Dependency | Default in repo | Reason |
|---|---:|---|
| PostgreSQL | RDS PostgreSQL 16 | Official docs list PostgreSQL 13.x, 14.4+, 15.x, 16.x, or 17.x as supported. PostgreSQL 14.0-14.3 are excluded. |
| Redis | ElastiCache Redis OSS 7.x | Redis 7.x is recommended for TFE active-active style external Redis usage. Redis 6.0 support ended for active-active deployments in April 2025. |
| Kubernetes | EKS 1.31 | HashiCorp Helm chart repo states Kubernetes 1.25+ is tested. |
| Helm | 3.x | HashiCorp Helm chart repo states Helm 3.0+ is tested. |
| TFE Helm chart | `hashicorp/terraform-enterprise` | Official HashiCorp Helm chart. Pin `tfe_chart_version` if your support matrix requires a specific chart version. |

Always verify the exact application version against the official HashiCorp / IBM Software Product Compatibility Report before production deployment.

---

## Repository layout

```text
.
├── stacks/tfe-eks/
│   ├── providers.tfcomponent.hcl
│   ├── variables.tfcomponent.hcl
│   ├── components.tfcomponent.hcl
│   ├── outputs.tfcomponent.hcl
│   └── deployments.tfdeploy.hcl
│
├── modules/
│   ├── network/
│   ├── eks/
│   ├── storage/
│   └── tfe-app/
│
├── examples/
│   └── deployments.example.tfdeploy.hcl
│
├── scripts/
│   ├── validate-inputs.sh
│   └── publish-to-github.sh
│
└── docs/
    ├── architecture.md
    ├── requirements-matrix.md
    └── operations.md
```

---

## High-level architecture

```text
                ┌─────────────────────────┐
                │ Terraform Stack          │
                │ tfe-eks                  │
                └───────────┬─────────────┘
                            │
          ┌─────────────────┼──────────────────┐
          │                 │                  │
          ▼                 ▼                  ▼
 ┌────────────────┐ ┌────────────────┐ ┌────────────────┐
 │ network        │ │ eks            │ │ storage        │
 │ VPC/Subnets    │ │ EKS/Node Group │ │ RDS/Redis/S3   │
 └───────┬────────┘ └───────┬────────┘ └───────┬────────┘
         │                  │                  │
         └──────────────────┼──────────────────┘
                            ▼
                    ┌────────────────┐
                    │ tfe_app        │
                    │ Helm Release   │
                    └────────────────┘
```

---

## Deployment dependency flow

```text
component.network.vpc_id
component.network.private_subnet_ids
            │
            ▼
eks.inputs.vpc_id / eks.inputs.subnet_ids
            │
            ▼
storage.inputs.vpc_id / storage.inputs.subnet_ids
            │
            ▼
tfe_app.inputs.cluster_name + storage DB/Redis/S3 outputs
```

No `terraform_remote_state` data source is required. The Stack passes values through `component.<name>.<output_name>`.

---

## Example deployment inputs

See:

```text
examples/deployments.example.tfdeploy.hcl
```

You can copy it to:

```text
stacks/tfe-eks/deployments.tfdeploy.hcl
```

and update values for your environment.

---

## Publish this as a public GitHub repo

```bash
cd tfe-eks-terraform-stacks
./scripts/publish-to-github.sh saumrai tfe-eks-terraform-stacks
```

Or manually:

```bash
git init
git add .
git commit -m "Initial TFE on EKS Terraform Stacks reference"
git branch -M main
git remote add origin git@github.com:<OWNER>/<REPO>.git
git push -u origin main
```

---

## Production notes

This repo is a strong reference foundation, but production deployments should also include:

- Private ingress and enterprise DNS/TLS design
- Customer-managed KMS keys
- RDS and Redis backups, maintenance windows, monitoring, and alarms
- S3 bucket replication/versioning/lifecycle policies
- Vault or external secrets integration instead of plaintext Stack inputs
- Explicit chart version pinning based on your tested TFE version
- Load balancer hostname and health check validation
- Support bundle / diagnostic readiness procedures

