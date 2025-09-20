output "ecs_cluster_name" {
  value = aws_ecs_cluster.ecs.name
}

output "green_ecs_service_name" {
  value = aws_ecs_service.green.name
}

output "red_ecs_service_name" {
  value = aws_ecs_service.red.name
}

output "green_ecs_service_id" {
  value = aws_ecs_service.green.id
}

output "red_ecs_service_id" {
  value = aws_ecs_service.red.id
}

output "green_ecs_taskdef_name" {
  value = aws_ecs_task_definition.green_td.family
}

output "red_ecs_taskdef_name" {
  value = aws_ecs_task_definition.red_td.family
}