output "cluster_name" {
  value = component.eks.cluster_name
}

output "tfe_hostname" {
  value = var.tfe_hostname
}

output "s3_bucket_name" {
  value = component.storage.s3_bucket_name
}

output "postgres_address" {
  value = component.storage.postgres_address
}

output "redis_primary_endpoint" {
  value = component.storage.redis_primary_endpoint
}
