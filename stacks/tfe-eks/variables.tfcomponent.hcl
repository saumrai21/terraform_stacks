variable "aws_region" {
  type        = string
  description = "AWS region to deploy into, for example ap-south-1."
}

variable "terraform_version_constraint" {
  type        = string
  description = "Terraform CLI version constraint expected for this Stack."
  default     = ">= 1.15.0"
}

variable "name_prefix" {
  type        = string
  description = "Common name prefix for AWS resources."
  default     = "tfe-eks"
}

variable "environment" {
  type        = string
  description = "Environment name."
  default     = "dev"
}

variable "vpc_cidr" {
  type        = string
  description = "VPC CIDR block."
  default     = "10.42.0.0/16"
}

variable "eks_version" {
  type        = string
  description = "EKS Kubernetes version."
  default     = "1.31"
}

variable "tfe_version" {
  type        = string
  description = "Terraform Enterprise application image tag, for example v202507-1. Do not use latest."
}

variable "tfe_chart_version" {
  type        = string
  description = "Optional terraform-enterprise Helm chart version. Leave blank to use latest available chart. Pin for production."
  default     = ""
}

variable "tfe_hostname" {
  type        = string
  description = "DNS hostname for Terraform Enterprise."
}

variable "tfe_license" {
  type        = string
  description = "Terraform Enterprise license content."
  sensitive   = true
}

variable "tfe_encryption_password" {
  type        = string
  description = "Terraform Enterprise encryption password."
  sensitive   = true
}

variable "registry_username" {
  type        = string
  description = "Username for images.releases.hashicorp.com. Usually terraform."
  default     = "terraform"
}

variable "registry_password" {
  type        = string
  description = "Password/token for images.releases.hashicorp.com. Often the TFE license content."
  sensitive   = true
}

variable "postgres_version" {
  type        = string
  description = "RDS PostgreSQL major version. Supported TFE values include 13.x, 14.4+, 15.x, 16.x, 17.x."
  default     = "16"
}

variable "redis_engine_version" {
  type        = string
  description = "ElastiCache Redis OSS engine version. Redis 7.x recommended."
  default     = "7.1"
}

variable "node_instance_types" {
  type        = list(string)
  description = "EKS managed node group instance types."
  default     = ["m6i.xlarge"]
}

variable "node_desired_size" {
  type        = number
  default     = 3
}

variable "node_min_size" {
  type        = number
  default     = 3
}

variable "node_max_size" {
  type        = number
  default     = 6
}

variable "db_instance_class" {
  type        = string
  default     = "db.m6i.large"
}

variable "redis_node_type" {
  type        = string
  default     = "cache.m7g.large"
}
