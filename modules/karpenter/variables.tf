variable "name" { type = string }
variable "environment" { type = string }
variable "cluster_name" { type = string }
variable "oidc_provider_arn" { type = string }
variable "node_security_group_id" { type = string }
variable "private_subnet_ids" { type = list(string) }
variable "enabled" {
  type    = bool
  default = true
}
variable "tags" {
  type    = map(string)
  default = {}
}
