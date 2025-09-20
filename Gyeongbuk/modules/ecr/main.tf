resource "aws_ecr_repository" "green" {
  name = "skills-green-repo"
  image_tag_mutability = "IMMUTABLE"

  encryption_configuration {
    encryption_type = "KMS"
    kms_key         = var.ecr_kms_arn
  }

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = "skills-green-repo"
  } 
}

resource "aws_ecr_repository" "red" {
  name = "skills-red-repo"
  image_tag_mutability = "IMMUTABLE"

  encryption_configuration {
    encryption_type = "KMS"
    kms_key         = var.ecr_kms_arn
  }

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = "skills-red-repo"
  } 
}