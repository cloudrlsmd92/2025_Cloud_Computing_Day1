resource "aws_kms_key" "rds" {
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 7

  tags = {
    Name = "rds-kms"
  }
}

resource "aws_kms_alias" "rds" {
  target_key_id          = aws_kms_key.rds.key_id
  name                   = "alias/rds-kms"
}

resource "aws_kms_key" "ecr" {
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 7

  tags = {
    Name = "ecr-kms"
  }
}

resource "aws_kms_alias" "ecr" {
  target_key_id          = aws_kms_key.ecr.key_id
  name                   = "alias/ecr-kms"
}