variable "name" { type = string }
variable "environment" { type = string }
variable "cluster_name" { type = string }
variable "alert_topic_arn" { type = string }

variable "log_retention_days" {
  type    = number
  default = 30
}

variable "tags" {
  type    = map(string)
  default = {}
}
