variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "azs" {
  type    = list(string)
  default = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
}

variable "domain_name" {
  type    = string
  default = ""
}

variable "cloudfront_certificate_arn" {
  type    = string
  default = ""
}

variable "certificate_subject_alternative_names" {
  type    = list(string)
  default = []
}

variable "create_certificate_validation_records" {
  type    = bool
  default = false
}

variable "alb_dns_name" {
  type    = string
  default = ""
}

variable "enable_edge" {
  type    = bool
  default = false
}

variable "github_org" {
  type    = string
  default = "Prasanna-1010-AWS"
}

variable "github_repo" {
  type    = string
  default = "astronomy-shop-main"
}

variable "gitops_repository_url" {
  type    = string
  default = "https://github.com/Prasanna-1010-AWS/astronomy-shop-gitops.git"
}

variable "github_oidc_provider_arn" {
  type    = string
  default = null
}

variable "alert_email" {
  type    = string
  default = ""
}

variable "enable_nat_gateway" {
  type    = bool
  default = true
}

variable "single_nat_gateway" {
  type    = bool
  default = false
}

variable "flow_logs_bucket_arn" {
  type    = string
  default = ""
}

variable "eks_endpoint_public_access" {
  type    = bool
  default = true
}

variable "eks_endpoint_public_access_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}

variable "enable_route53" {
  type    = bool
  default = false
}

variable "route53_zone_name" {
  type    = string
  default = ""
}

variable "route53_zone_id" {
  type    = string
  default = null
}

variable "route53_record_name" {
  type    = string
  default = ""
}

variable "route53_zone_arns" {
  type    = list(string)
  default = ["arn:aws:route53:::hostedzone/*"]
}

variable "create_route53_zone" {
  type    = bool
  default = false
}

variable "app_namespaces" {
  type = map(object({
    enforce              = optional(string, "baseline")
    audit                = optional(string, "restricted")
    warn                 = optional(string, "restricted")
    labels               = optional(map(string), {})
    default_deny_ingress = optional(bool, true)
    default_deny_egress  = optional(bool, false)
    allow_dns_egress     = optional(bool, true)
  }))
  default = {}
}

variable "app_namespace" {
  type    = string
  default = ""
}

variable "enable_external_secrets" {
  type    = bool
  default = true
}

variable "enable_kyverno" {
  type    = bool
  default = false
}

variable "kyverno_chart_version" {
  type    = string
  default = null
}

variable "kyverno_values" {
  type    = list(string)
  default = []
}

variable "enable_signed_image_policy" {
  type    = bool
  default = false
}

variable "signed_image_repository_patterns" {
  type    = list(string)
  default = []
}

variable "cosign_subject_regexp" {
  type    = string
  default = "https://github.com/Prasanna-1010-AWS/astronomy-shop-main/.github/workflows/.+@refs/heads/main"
}

variable "create_gitops_root_application" {
  type    = bool
  default = true
}

variable "workload_min_replicas" {
  type    = number
  default = 2
}

variable "workload_max_replicas" {
  type    = number
  default = 8
}

variable "enable_kubecost" {
  type    = bool
  default = false
}

variable "enable_guardduty" {
  type    = bool
  default = true
}

variable "enable_security_hub" {
  type    = bool
  default = true
}

variable "enable_rds" {
  type    = bool
  default = true
}

variable "enable_redis" {
  type    = bool
  default = true
}

variable "enable_velero" {
  type    = bool
  default = true
}

variable "enable_backup" {
  type    = bool
  default = true
}

variable "enable_finops" {
  type    = bool
  default = true
}

variable "kubecost_chart_version" {
  type    = string
  default = null
}

variable "kubecost_values" {
  type    = list(string)
  default = []
}

variable "enable_identity_center" {
  type    = bool
  default = false
}

variable "identity_store_id" {
  type    = string
  default = null
}

variable "sso_instance_arn" {
  type    = string
  default = null
}

variable "identity_center_account_id" {
  type    = string
  default = null
}

variable "identity_permission_sets" {
  type = map(object({
    description      = optional(string, null)
    session_duration = optional(string, "PT8H")
    managed_policies = optional(list(string), [])
  }))
  default = {}
}

variable "identity_group_assignments" {
  type = map(object({
    group_id            = string
    permission_set_name = string
  }))
  default = {}
}

variable "enable_cloudtrail" {
  type    = bool
  default = true
}

variable "enable_config" {
  type    = bool
  default = false
}

variable "cloudwatch_log_retention_days" {
  type    = number
  default = 30
}

variable "enable_dr_replica_bucket" {
  type    = bool
  default = false
}
