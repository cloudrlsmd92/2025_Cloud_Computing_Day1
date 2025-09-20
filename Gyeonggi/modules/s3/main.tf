resource "aws_s3_bucket" "green" {
  bucket   = "ws25-cd-green-artifact-${var.player_number}"
}

resource "aws_s3_bucket" "red" {
  bucket   = "ws25-cd-red-artifact-${var.player_number}"
}

resource "aws_s3_bucket_versioning" "green_versioning" {
  bucket = aws_s3_bucket.green.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_versioning" "red_versioning" {
  bucket = aws_s3_bucket.red.id

  versioning_configuration {
    status = "Enabled"
  }
}