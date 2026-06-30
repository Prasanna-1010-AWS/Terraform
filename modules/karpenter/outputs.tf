output "controller_role_arn" { value = try(module.karpenter[0].iam_role_arn, null) }
output "node_role_name" { value = try(module.karpenter[0].node_iam_role_name, null) }
