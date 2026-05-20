# Terraform Enterprise dependency requirements

This repository uses conservative defaults and links the assumptions to official HashiCorp documentation.

## PostgreSQL

Default: `postgres_version = "16"`

Official HashiCorp documentation lists supported external PostgreSQL versions as:

- PostgreSQL 13.x
- PostgreSQL 14.4 and above
- PostgreSQL 15.x
- PostgreSQL 16.x
- PostgreSQL 17.x

PostgreSQL 14.0, 14.1, 14.2, and 14.3 are not supported due to a known PostgreSQL defect.

## Redis

Default: Redis OSS 7.x through ElastiCache.

Redis 7.x is recommended for Terraform Enterprise active-active style external Redis deployments. Redis 6.0 reached end of life and support ended for active-active deployments in April 2025.

## Kubernetes and Helm

The official HashiCorp `terraform-enterprise` Helm chart repository states:

- Helm 3.0+ is tested
- Kubernetes 1.25+ is tested

This repository defaults to EKS 1.31.

## Terraform Enterprise Helm chart

This repo uses the official chart:

```text
hashicorp/terraform-enterprise
```

The chart can be pinned with:

```hcl
tfe_chart_version = "<chart-version>"
```

If blank, Terraform uses the latest available chart from the HashiCorp Helm repository. For production, pin the chart version validated with the selected Terraform Enterprise release.

## Terraform Enterprise image version

Terraform Enterprise image version is controlled by:

```hcl
tfe_version = "v202507-1"
```

`latest` is intentionally not used. HashiCorp documentation states to replace the image tag with a concrete Terraform Enterprise release version.

