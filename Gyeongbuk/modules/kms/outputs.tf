output "secrets_kms_id" {
  value = aws_kms_key.secrets.id
}

output "secrets_kms_arn" {
  value = aws_kms_key.secrets.arn
}

output "ecr_kms_id" {
  value = aws_kms_key.ecr.id
}

output "ecr_kms_arn" {
  value = aws_kms_key.ecr.arn
}