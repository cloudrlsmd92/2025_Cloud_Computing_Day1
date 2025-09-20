output "rds_kms_arn" {
  value = aws_kms_key.rds.arn
}

output "ecr_kms_id" {
  value = aws_kms_alias.ecr.id
}