variable "name" { type = string }
variable "environment" { type = string }
variable "alert_email" { type = string }
variable "enable_monitoring_stack" {
  type    = bool
  default = true
}
variable "tags" {
  type    = map(string)
  default = {}
}
