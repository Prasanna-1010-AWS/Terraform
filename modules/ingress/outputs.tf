output "aws_load_balancer_controller_release" { value = helm_release.aws_load_balancer_controller.name }
output "aws_load_balancer_controller_role_arn" { value = aws_iam_role.aws_load_balancer_controller.arn }
output "external_dns_role_arn" { value = aws_iam_role.external_dns.arn }
output "cert_manager_role_arn" { value = aws_iam_role.cert_manager.arn }
