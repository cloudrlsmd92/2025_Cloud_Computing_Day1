resource "aws_ecr_repository" "green" {
  name = "green"

  encryption_configuration {
    encryption_type="KMS"
    kms_key = "${var.ecr_kms_id}"
  }

  force_delete = true

  tags = {
    Name = "green"
  } 
}


resource "aws_ecr_repository" "red" {
  name = "red"

  encryption_configuration {
    encryption_type="KMS"
    kms_key = "${var.ecr_kms_id}"
  }

  force_delete = true

  tags = {
    Name = "red"
  } 
}

resource "aws_ecr_repository" "alpine" {
  name = "alpine"

  force_delete = true

  tags = {
    Name = "alpine"
  }
}