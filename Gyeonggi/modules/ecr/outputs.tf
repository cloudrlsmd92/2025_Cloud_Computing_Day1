output "green_ecr_name" {
  value = aws_ecr_repository.green.name
}

output "red_ecr_name" {
  value = aws_ecr_repository.red.name
}

output "firelens_ecr_name" {
  value = aws_ecr_repository.firelens.name
}

output "green_ecr_url" {
  value = aws_ecr_repository.green.repository_url
}

output "red_ecr_url" {
  value = aws_ecr_repository.red.repository_url
}

output "firelens_ecr_url" {
  value = aws_ecr_repository.firelens.repository_url
}