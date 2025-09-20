resource "aws_kms_key" "kms" {
  key_usage               = "ENCRYPT_DECRYPT"
  enable_key_rotation     = true
  deletion_window_in_days = 7

  tags = {
    Name = "ws25-kms"
  }
}

resource "aws_kms_alias" "kms" {
  target_key_id          = aws_kms_key.kms.key_id
  name                   = "alias/ws25-kms"
}