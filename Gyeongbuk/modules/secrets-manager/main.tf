resource "aws_secretsmanager_secret" "db" {
  name = "skills-secrets"
  kms_key_id = var.secrets_kms_arn
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id     = aws_secretsmanager_secret.db.id
  secret_string = jsonencode({
    "DB_USER"            = var.rds_username,
    "DB_PASSWD"          = var.rds_password,
    "DB_URL"             = "${var.rds_address}:${var.rds_port}"
  })
}

resource "aws_secretsmanager_secret" "github" {
  name = "skills-github-token"
  kms_key_id = var.secrets_kms_arn
}

resource "aws_secretsmanager_secret_version" "github" {
  secret_id        = aws_secretsmanager_secret.github.id
  secret_string    = jsonencode({
    "GITHUB_USER"              = var.github_user,
    "GITHUB_ACCESS_TOKEN"      = var.github_access_token
  })
}
