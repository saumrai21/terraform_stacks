# Example deployment. Replace values with your own environment values.
# Sensitive values should be supplied through HCP Terraform / TFE sensitive variables or variable sets.

deployment "dev" {
  inputs = {
    aws_region                   = "ap-south-1"
    terraform_version_constraint = ">= 1.15.0"
    name_prefix                  = "tfe-eks-dev"
    environment                  = "dev"
    vpc_cidr                     = "10.42.0.0/16"
    eks_version                  = "1.31"

    # Use a concrete TFE version. Do not use latest.
    tfe_version       = "v202507-1"
    tfe_chart_version = ""
    tfe_hostname      = "tfe.example.com"

    # Supply these through sensitive variables in HCP Terraform/TFE.
    tfe_license             = "REPLACE_WITH_SENSITIVE_VARIABLE"
    tfe_encryption_password = "REPLACE_WITH_SENSITIVE_VARIABLE"
    registry_username       = "terraform"
    registry_password       = "REPLACE_WITH_SENSITIVE_VARIABLE"
  }
}
