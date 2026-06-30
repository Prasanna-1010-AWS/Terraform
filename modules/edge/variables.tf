variable "name" { type = string }
variable "environment" { type = string }
variable "domain_name" { type = string }
variable "alb_dns_name" { type = string }
variable "certificate_arn" { type = string }
variable "rate_limit_per_5_min" { type = number }
variable "tags" {
  type    = map(string)
  default = {}
}
