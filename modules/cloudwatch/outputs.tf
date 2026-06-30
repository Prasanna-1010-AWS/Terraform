output "application_log_group_name" { value = aws_cloudwatch_log_group.application.name }
output "dashboard_name" { value = aws_cloudwatch_dashboard.platform.dashboard_name }
