variable "name" { type = string }
variable "environment" { type = string }
variable "kms_key_arn" { type = string }

variable "enable_replica_bucket" {
  type    = bool
  default = false
}

variable "tags" {
  type    = map(string)
  default = {}
}
