variable "name" { type = string }
variable "environment" { type = string }

variable "namespace" {
  type    = string
  default = "astronomy-shop"
}

variable "create_namespace" {
  type    = bool
  default = true
}

variable "services" {
  type    = list(string)
  default = []
}

variable "enable_external_secrets" {
  type    = bool
  default = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
