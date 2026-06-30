locals {
  project                 = "astronomy-shop"
  environment             = "staging"
  app_namespace           = local.environment
  effective_app_namespace = var.app_namespace != "" ? var.app_namespace : local.app_namespace

  services = [
    "cart",
    "checkout",
    "currency",
    "frontend",
    "frontend-proxy",
    "image-provider",
    "product-catalog",
    "payment",
    "recommendation"
  ]

  app_namespaces = {
    (local.effective_app_namespace) = {
      enforce              = "baseline"
      audit                = "restricted"
      warn                 = "restricted"
      labels               = local.common_tags
      default_deny_ingress = true
      default_deny_egress  = false
      allow_dns_egress     = true
    }
  }

  common_tags = {
    Project       = local.project
    Application   = local.project
    Service       = local.project
    Component     = "platform"
    Environment   = local.environment
    ManagedBy     = "Terraform"
    TerraformRoot = "environments/${local.environment}"
    Repository    = var.github_repo
    Owner         = var.github_org
    Region        = var.aws_region
    CostCenter    = "devsecops-learning"
  }
}
