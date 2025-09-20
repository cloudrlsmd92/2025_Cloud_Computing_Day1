output "db_secrets_manager_id" {
  value = aws_secretsmanager_secret.db.id
}

output "db_secrets_manager_arn" {
  value = aws_secretsmanager_secret.db.arn
}