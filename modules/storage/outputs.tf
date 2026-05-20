output "postgres_address" { value = aws_db_instance.postgres.address }
output "postgres_port" { value = aws_db_instance.postgres.port }
output "database_name" { value = aws_db_instance.postgres.db_name }
output "database_username" { value = aws_db_instance.postgres.username }
output "database_password" { value = random_password.db.result sensitive = true }
output "redis_primary_endpoint" { value = aws_elasticache_replication_group.redis.primary_endpoint_address }
output "redis_port" { value = aws_elasticache_replication_group.redis.port }
output "redis_auth_token" { value = random_password.redis.result sensitive = true }
output "s3_bucket_name" { value = aws_s3_bucket.tfe.bucket }
