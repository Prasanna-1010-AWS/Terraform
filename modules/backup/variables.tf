variable "name" { type = string }
variable "environment" { type = string }
variable "kms_key_arn" { type = string }

variable "enable_backup" {
  type    = bool
  default = true
}

variable "backup_resource_arns" {
  type    = list(string)
  default = []
}

variable "tags" {
  type    = map(string)
  default = {}
}
