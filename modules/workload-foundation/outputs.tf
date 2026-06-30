output "namespace" { value = var.namespace }
output "service_accounts" { value = keys(kubernetes_service_account_v1.service) }
