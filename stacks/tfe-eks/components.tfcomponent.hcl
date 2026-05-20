locals {
  common_tags = {
    ManagedBy   = "Terraform"
    Repository  = "tfe-eks-terraform-stacks"
    Environment = var.environment
  }
}

component "network" {
  source = "../../modules/network"

  inputs = {
    name_prefix = var.name_prefix
    environment = var.environment
    vpc_cidr    = var.vpc_cidr
    aws_region  = var.aws_region
    tags        = local.common_tags
  }

  providers = {
    aws = provider.aws.this
  }
}

component "eks" {
  source = "../../modules/eks"

  inputs = {
    name_prefix         = var.name_prefix
    environment         = var.environment
    cluster_version     = var.eks_version
    vpc_id              = component.network.vpc_id
    private_subnet_ids  = component.network.private_subnet_ids
    node_instance_types = var.node_instance_types
    node_desired_size   = var.node_desired_size
    node_min_size       = var.node_min_size
    node_max_size       = var.node_max_size
    tags                = local.common_tags
  }

  providers = {
    aws = provider.aws.this
  }
}

component "storage" {
  source = "../../modules/storage"

  inputs = {
    name_prefix          = var.name_prefix
    environment          = var.environment
    vpc_id               = component.network.vpc_id
    private_subnet_ids   = component.network.private_subnet_ids
    eks_node_sg_id       = component.eks.node_security_group_id
    postgres_version     = var.postgres_version
    db_instance_class    = var.db_instance_class
    redis_engine_version = var.redis_engine_version
    redis_node_type      = var.redis_node_type
    tags                 = local.common_tags
  }

  providers = {
    aws = provider.aws.this
  }
}

component "tfe_app" {
  source = "../../modules/tfe-app"

  inputs = {
    namespace                = "terraform-enterprise"
    tfe_hostname             = var.tfe_hostname
    tfe_version              = var.tfe_version
    tfe_chart_version        = var.tfe_chart_version
    tfe_license              = var.tfe_license
    tfe_encryption_password  = var.tfe_encryption_password
    registry_username        = var.registry_username
    registry_password        = var.registry_password
    database_host            = component.storage.postgres_address
    database_port            = component.storage.postgres_port
    database_name            = component.storage.database_name
    database_user            = component.storage.database_username
    database_password        = component.storage.database_password
    redis_host               = component.storage.redis_primary_endpoint
    redis_port               = component.storage.redis_port
    redis_password           = component.storage.redis_auth_token
    object_storage_bucket    = component.storage.s3_bucket_name
    object_storage_region    = var.aws_region
  }

  providers = {
    kubernetes = provider.kubernetes.eks
    helm       = provider.helm.eks
  }
}
