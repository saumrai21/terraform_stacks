# Architecture

## Stack model

This repository models the platform as one Terraform Stack with four components:

```text
network → eks → storage → tfe_app
```

Each component sources a Terraform module.

```text
Stack
 ├── component.network  → modules/network
 ├── component.eks      → modules/eks
 ├── component.storage  → modules/storage
 └── component.tfe_app  → modules/tfe-app
```

## Why Stacks here?

Traditional Terraform implementations often solve this with:

- Multiple root modules
- Multiple workspaces
- `terraform_remote_state`
- TFE run triggers
- CI/CD pipeline sequencing
- Wrapper scripts

Stacks allow the dependency graph to be expressed directly in Terraform configuration:

```hcl
component "eks" {
  inputs = {
    vpc_id     = component.network.vpc_id
    subnet_ids = component.network.private_subnet_ids
  }
}
```

## Component responsibilities

### network

Creates foundational AWS networking:

- VPC
- Public subnets
- Private subnets
- NAT gateways
- EKS subnet tags

### eks

Creates the Kubernetes platform:

- EKS control plane
- Managed node group
- OIDC provider
- AWS authentication outputs

### storage

Creates TFE external services:

- RDS PostgreSQL
- ElastiCache Redis
- S3 object storage
- Security groups

### tfe_app

Deploys Terraform Enterprise:

- Namespace
- Docker registry secret
- TFE Kubernetes Secret
- Helm release using `hashicorp/terraform-enterprise`

