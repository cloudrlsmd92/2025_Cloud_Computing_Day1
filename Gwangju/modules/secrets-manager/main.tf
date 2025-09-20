resource "aws_secretsmanager_secret" "db" {
  name = "gj2025-eks-cluster-catalog-secret"
}

resource "aws_secretsmanager_secret" "github" {
  name = "gj2025-github-token"
}

resource "aws_secretsmanager_secret" "db-proxy" {
  name = "gj2025-rds-credentials"
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id        = aws_secretsmanager_secret.github.id
  secret_string    = jsonencode({
    "GITHUB_USER"              = var.github_user,
    "GITHUB_ACCESS_TOKEN"      = var.github_access_token
  })
}
