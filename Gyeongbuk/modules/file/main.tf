resource "random_string" "file_random" {
  length  = 3
  upper   = false
  lower   = false
  numeric = true
  special = false
}

resource "aws_s3_bucket" "image" {
  bucket        = "skills-image-${random_string.file_random.result}"
  force_destroy = true
}

resource "null_resource" "upload_src_folder" {
  provisioner "local-exec" {
    command = "aws s3 sync ${path.module}/../../src s3://${aws_s3_bucket.image.id}/ --delete"
  }

  triggers = {
    always_run = timestamp()
  }
}