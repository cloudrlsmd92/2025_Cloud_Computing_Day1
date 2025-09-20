resource "aws_kms_key" "secrets" {
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 7

  tags = {
    Name = "secrets-kms"
  }
}

resource "aws_kms_alias" "secrets" {
  target_key_id          = aws_kms_key.secrets.key_id
  name                   = "alias/secrets"
}

resource "aws_kms_key" "ecr" {
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 7
  
  tags = {
    Name = "ecr-kms"
  }
}

resource "aws_kms_alias" "ecr" {
  target_key_id = aws_kms_key.ecr.key_id
  name = "alias/ecr-kms"
}

resource "aws_kms_key" "eks" {
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 7
  
  tags = {
    Name = "eks-kms"
  }
}

resource "aws_kms_alias" "eks" {
  target_key_id = aws_kms_key.eks.key_id
  name = "alias/eks-kms"
}