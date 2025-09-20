output "hub_log_group_arn" {
  value = aws_cloudwatch_log_group.hub.arn
}

output "app_log_group_arn" {
  value = aws_cloudwatch_log_group.app.arn
}