variable "name" { type = string }
variable "environment" { type = string }
variable "vpc_id" { type = string }
variable "database_subnet_group_name" { type = string }
variable "database_subnet_ids" { type = list(string) }
variable "app_security_group_ids" { type = list(string) }

variable "enable_rds" {
  type    = bool
  default = false
}

variable "rds_instance_class" { type = string }
variable "rds_allocated_storage" { type = number }
variable "rds_multi_az" {
  type    = bool
  default = true
}
variable "rds_backup_retention_period" {
  type    = number
  default = 14
}
variable "rds_performance_insights_enabled" {
  type    = bool
  default = true
}

variable "enable_redis" {
  type    = bool
  default = true
}

variable "redis_node_type" { type = string }
variable "redis_num_cache_nodes" { type = number }
variable "kms_key_arn" { type = string }
variable "tags" {
  type    = map(string)
  default = {}
}
