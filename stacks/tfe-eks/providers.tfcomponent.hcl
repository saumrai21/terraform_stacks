required_providers {
  aws = {
    source  = "hashicorp/aws"
    version = "~> 5.0"
  }

  kubernetes = {
    source  = "hashicorp/kubernetes"
    version = "~> 2.35"
  }

  helm = {
    source  = "hashicorp/helm"
    version = "~> 2.17"
  }
}

provider "aws" "this" {
  config {
    region = var.aws_region
  }
}

# These providers are configured from EKS component outputs.
# The AWS CLI must be available to the run environment so the provider can obtain an EKS auth token.
provider "kubernetes" "eks" {
  config {
    host                   = component.eks.cluster_endpoint
    cluster_ca_certificate = base64decode(component.eks.cluster_certificate_authority_data)

    exec {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args        = ["eks", "get-token", "--cluster-name", component.eks.cluster_name, "--region", var.aws_region]
    }
  }
}

provider "helm" "eks" {
  config {
    kubernetes {
      host                   = component.eks.cluster_endpoint
      cluster_ca_certificate = base64decode(component.eks.cluster_certificate_authority_data)

      exec {
        api_version = "client.authentication.k8s.io/v1beta1"
        command     = "aws"
        args        = ["eks", "get-token", "--cluster-name", component.eks.cluster_name, "--region", var.aws_region]
      }
    }
  }
}
