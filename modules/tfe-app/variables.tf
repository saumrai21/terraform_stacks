variable "namespace" { type = string }
variable "tfe_hostname" { type = string }
variable "tfe_version" { type = string }
variable "tfe_chart_version" { type = string default = "" }
variable "tfe_license" { type = string sensitive = true }
variable "tfe_encryption_password" { type = string sensitive = true }
variable "registry_username" { type = string }
variable "registry_password" { type = string sensitive = true }
variable "database_host" { type = string }
variable "database_port" { type = number }
variable "database_name" { type = string }
variable "database_user" { type = string }
variable "database_password" { type = string sensitive = true }
variable "redis_host" { type = string }
variable "redis_port" { type = number }
variable "redis_password" { type = string sensitive = true }
variable "object_storage_bucket" { type = string }
variable "object_storage_region" { type = string }
