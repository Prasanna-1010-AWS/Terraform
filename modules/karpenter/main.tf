module "karpenter" {
  count = var.enabled ? 1 : 0

  source  = "terraform-aws-modules/eks/aws//modules/karpenter"
  version = "~> 20.0"

  cluster_name           = var.cluster_name
  irsa_oidc_provider_arn = var.oidc_provider_arn
  enable_irsa            = true

  tags = var.tags
}

resource "aws_ec2_tag" "subnet_discovery" {
  for_each = var.enabled ? {
    for idx, subnet_id in var.private_subnet_ids : idx => subnet_id
  } : {}

  resource_id = each.value
  key         = "karpenter.sh/discovery"
  value       = var.cluster_name
}

resource "aws_ec2_tag" "security_group_discovery" {
  count       = var.enabled ? 1 : 0
  resource_id = var.node_security_group_id
  key         = "karpenter.sh/discovery"
  value       = var.cluster_name
}
