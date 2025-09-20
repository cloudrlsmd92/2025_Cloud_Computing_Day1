output "green_codedeploy_app_name" {
  value = aws_codedeploy_app.green.name
}

output "green_codedeploy_group_name" {
  value = aws_codedeploy_deployment_group.green.deployment_group_name
}

output "red_codeploy_app_name" {
  value = aws_codedeploy_app.red.name
}

output "red_codeploy_group_name" {
  value = aws_codedeploy_deployment_group.red.deployment_group_name
}