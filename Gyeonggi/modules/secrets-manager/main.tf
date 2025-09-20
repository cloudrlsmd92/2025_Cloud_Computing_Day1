resource "aws_secretsmanager_secret" "db" {
  name = "ws25/secret/key"
  kms_key_id = var.kms_arn
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id     = aws_secretsmanager_secret.db.id
  
  secret_string = jsonencode({
    "DB_USER"            = var.rds_username,
    "DB_PASSWD"          = var.rds_password,
    "DB_URL"             = "${var.rds_endpoint}:${var.rds_port}"
  })
}

resource "aws_kms_key_policy" "kms" {
  key_id = var.kms_id
  policy = jsonencode({
    Version = "2012-10-17",
    Id      = "kms-policy",
    Statement: [
      {
        Sid    = "Enable IAM User Permissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.caller.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid      = "Allow SecretsManager to use key"
        Effect   = "Allow"
        Principal = {
          Service = "secretsmanager.amazonaws.com"
        }
        Action   = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "kms:ViaService" = "secretsmanager.${data.aws_region.caller.name}.amazonaws.com"
          }
        }
      }
    ]
  })
}