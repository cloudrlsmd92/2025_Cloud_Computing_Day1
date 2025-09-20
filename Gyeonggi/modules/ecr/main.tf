resource "aws_ecr_repository" "green" {
  name = "green"
  image_tag_mutability = "IMMUTABLE"
  force_delete = true

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = "green"
  } 
}

resource "aws_ecr_repository" "red" {
  name = "red"
  image_tag_mutability = "IMMUTABLE"
  force_delete = true

  encryption_configuration {
    encryption_type="KMS"
    kms_key = "${var.kms_id}"
  }

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = "red"
  } 
}

resource "aws_ecr_repository" "firelens" {
  name = "firelens"
  force_delete = true

  tags = {
    Name = "firelens"
  } 
}