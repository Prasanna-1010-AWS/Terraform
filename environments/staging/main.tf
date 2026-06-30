module "networking" {
  source = "../../modules/networking"

  name                  = local.project
  environment           = local.environment
  vpc_cidr              = "10.20.0.0/16"
  azs                   = var.azs
  public_subnet_cidrs   = ["10.20.0.0/24", "10.20.1.0/24", "10.20.2.0/24"]
  private_subnet_cidrs  = ["10.20.10.0/24", "10.20.11.0/24", "10.20.12.0/24"]
  database_subnet_cidrs = ["10.20.20.0/24", "10.20.21.0/24", "10.20.22.0/24"]
  enable_nat_gateway    = var.enable_nat_gateway
  single_nat_gateway    = var.single_nat_gateway
  flow_logs_bucket_arn  = var.flow_logs_bucket_arn
  tags                  = local.common_tags
}

module "security" {
  source = "../../modules/security"

  name                = local.project
  environment         = local.environment
  enable_guardduty    = var.enable_guardduty
  enable_security_hub = var.enable_security_hub
  tags                = local.common_tags
}

module "identity" {
  source = "../../modules/identity"

  name                  = local.project
  environment           = local.environment
  enable_identity_center = var.enable_identity_center
  identity_store_id     = var.identity_store_id
  sso_instance_arn      = var.sso_instance_arn
  account_id            = var.identity_center_account_id
  permission_sets       = var.identity_permission_sets
  group_assignments     = var.identity_group_assignments
  tags                  = local.common_tags
}

module "ecr" {
  source = "../../modules/ecr"

  name         = local.project
  repositories = local.services
  tags         = local.common_tags
}

module "eks" {
  source = "../../modules/eks"

  name                                 = local.project
  environment                          = local.environment
  cluster_version                      = "1.36"
  vpc_id                               = module.networking.vpc_id
  private_subnet_ids                   = module.networking.private_subnet_ids
  cluster_endpoint_public_access       = var.eks_endpoint_public_access
  cluster_endpoint_public_access_cidrs = var.eks_endpoint_public_access_cidrs
  node_instance_types                  = ["t3.large"]
  node_min_size                        = 1
  node_desired_size                    = 3
  node_max_size                        = 8
  tags                                 = local.common_tags
}

module "karpenter" {
  source = "../../modules/karpenter"

  name                   = local.project
  environment            = local.environment
  cluster_name           = module.eks.cluster_name
  oidc_provider_arn      = module.eks.oidc_provider_arn
  node_security_group_id = module.eks.node_security_group_id
  private_subnet_ids     = module.networking.private_subnet_ids
  tags                   = local.common_tags
}

module "ingress" {
  source = "../../modules/ingress"

  name              = local.project
  environment       = local.environment
  cluster_name      = module.eks.cluster_name
  vpc_id            = module.networking.vpc_id
  oidc_provider_arn = module.eks.oidc_provider_arn
  route53_zone_arns = var.route53_zone_arns
  tags              = local.common_tags
}

module "argo_rollouts" {
  source = "../../modules/argo-rollouts"

  depends_on = [module.eks]
}

module "kubernetes_security" {
  source = "../../modules/kubernetes-security"

  namespaces                       = length(var.app_namespaces) > 0 ? var.app_namespaces : local.app_namespaces
  enable_kyverno                   = var.enable_kyverno
  kyverno_chart_version            = var.kyverno_chart_version
  kyverno_values                   = var.kyverno_values
  enable_signed_image_policy       = var.enable_signed_image_policy
  signed_image_namespaces          = [local.effective_app_namespace]
  signed_image_repository_patterns = length(var.signed_image_repository_patterns) > 0 ? var.signed_image_repository_patterns : ["*.dkr.ecr.${var.aws_region}.amazonaws.com/${local.project}/*"]
  cosign_subject_regexp            = var.cosign_subject_regexp

  depends_on = [module.eks]
}

module "workload_foundation" {
  source = "../../modules/workload-foundation"

  name                    = local.project
  environment             = local.environment
  namespace               = local.effective_app_namespace
  create_namespace        = false
  services                = local.services
  enable_external_secrets = var.enable_external_secrets
  tags                    = local.common_tags

  depends_on = [module.eks, module.kubernetes_security]
}

module "data_stores" {
  source = "../../modules/data-stores"

  name                       = local.project
  environment                = local.environment
  vpc_id                     = module.networking.vpc_id
  database_subnet_group_name = module.networking.database_subnet_group_name
  database_subnet_ids        = module.networking.database_subnet_ids
  app_security_group_ids     = [module.eks.node_security_group_id]
  enable_rds                 = var.enable_rds
  rds_instance_class         = "db.t4g.small"
  rds_allocated_storage      = 50
  enable_redis               = var.enable_redis
  redis_node_type            = "cache.t4g.small"
  redis_num_cache_nodes      = 2
  kms_key_arn                = module.security.kms_key_arn
  tags                       = local.common_tags
}

module "disaster_recovery" {
  source = "../../modules/disaster-recovery"

  name                  = local.project
  environment           = local.environment
  kms_key_arn           = module.security.kms_key_arn
  enable_replica_bucket = var.enable_dr_replica_bucket
  tags                  = local.common_tags
}

module "app_storage" {
  source = "../../modules/app-storage"

  name                               = local.project
  environment                        = local.environment
  kms_key_arn                        = module.security.kms_key_arn
  enable_replication                 = var.enable_dr_replica_bucket
  replication_destination_bucket_arn = module.disaster_recovery.replica_bucket_arn
  tags                               = local.common_tags
}

module "certificates" {
  source = "../../modules/certificates"

  providers = {
    aws = aws.us_east_1
  }

  name                      = local.project
  environment               = local.environment
  domain_name               = var.domain_name
  subject_alternative_names = var.certificate_subject_alternative_names
  route53_zone_id           = var.route53_zone_id
  create_validation_records = var.create_certificate_validation_records
  tags                      = local.common_tags
}

module "edge" {
  count  = var.enable_edge ? 1 : 0
  source = "../../modules/edge"

  providers = {
    aws = aws.us_east_1
  }

  name                 = local.project
  environment          = local.environment
  domain_name          = var.domain_name
  alb_dns_name         = var.alb_dns_name
  certificate_arn      = var.cloudfront_certificate_arn != "" ? var.cloudfront_certificate_arn : (module.certificates.certificate_arn != null ? module.certificates.certificate_arn : "")
  rate_limit_per_5_min = 10000
  tags                 = local.common_tags
}

module "route53" {
  count  = var.enable_route53 && var.enable_edge ? 1 : 0
  source = "../../modules/route53"

  name                      = local.project
  environment               = local.environment
  create_zone               = var.create_route53_zone
  zone_id                   = var.route53_zone_id
  zone_name                 = var.route53_zone_name != "" ? var.route53_zone_name : var.domain_name
  record_name               = var.route53_record_name
  primary_alias_domain_name = module.edge[0].cloudfront_domain_name
  primary_alias_zone_id     = module.edge[0].cloudfront_hosted_zone_id
  tags                      = local.common_tags
}

module "cicd" {
  source = "../../modules/cicd"

  name                = local.project
  environment         = local.environment
  github_org               = var.github_org
  github_repo              = var.github_repo
  github_oidc_provider_arn = var.github_oidc_provider_arn
  ecr_repository_arns      = module.ecr.repository_arns
  tags                     = local.common_tags
}

module "gitops" {
  source = "../../modules/gitops"

  name                    = local.project
  environment             = local.environment
  repository_url          = var.gitops_repository_url
  root_application_path   = "gitops/argocd/appsets/${local.environment}"
  target_revision         = "main"
  create_root_application = var.create_gitops_root_application
  tags                    = local.common_tags

  depends_on = [
    module.eks,
    module.ingress,
    module.karpenter,
    module.data_stores,
    module.ecr,
    module.workload_foundation
  ]
}

module "observability" {
  source = "../../modules/observability"

  name        = local.project
  environment = local.environment
  alert_email = var.alert_email
  tags        = local.common_tags
}

module "cloudwatch" {
  source = "../../modules/cloudwatch"

  name               = local.project
  environment        = local.environment
  cluster_name       = module.eks.cluster_name
  alert_topic_arn    = module.observability.alerts_topic_arn
  log_retention_days = var.cloudwatch_log_retention_days
  tags               = local.common_tags
}

module "governance" {
  source = "../../modules/governance"

  name              = local.project
  environment       = local.environment
  enable_cloudtrail = var.enable_cloudtrail
  enable_config     = var.enable_config
  tags              = local.common_tags
}

module "velero" {
  count  = var.enable_velero ? 1 : 0
  source = "../../modules/velero"

  name              = local.project
  environment       = local.environment
  oidc_provider_arn = module.eks.oidc_provider_arn
  kms_key_arn       = module.security.kms_key_arn
  tags              = local.common_tags

  depends_on = [module.eks]
}

module "backup" {
  count  = var.enable_backup ? 1 : 0
  source = "../../modules/backup"

  name        = local.project
  environment = local.environment
  enable_backup = var.enable_backup
  kms_key_arn = module.security.kms_key_arn
  backup_resource_arns = compact([
    module.data_stores.rds_instance_arn,
    module.data_stores.redis_replication_group_arn
  ])
  tags = local.common_tags
}

module "finops" {
  count  = var.enable_finops ? 1 : 0
  source = "../../modules/finops"

  name                   = local.project
  environment            = local.environment
  monthly_budget_usd     = 350
  alert_email            = var.alert_email
  enable_kubecost        = var.enable_kubecost
  kubecost_chart_version = var.kubecost_chart_version
  kubecost_values        = var.kubecost_values
  tags                   = local.common_tags

  depends_on = [module.eks]
}
