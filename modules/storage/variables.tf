variable "name_prefix" { type = string }
variable "environment" { type = string }
variable "vpc_id" { type = string }
variable "private_subnet_ids" { type = list(string) }
variable "eks_node_sg_id" { type = string }
variable "postgres_version" { type = string }
variable "db_instance_class" { type = string }
variable "redis_engine_version" { type = string }
variable "redis_node_type" { type = string }
variable "tags" { type = map(string) default = {} }
