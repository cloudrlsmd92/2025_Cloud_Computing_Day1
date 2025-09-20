resource "random_string" "random" {
  length  = 4
  upper   = false
  lower   = true
  numeric = false
  special = false
}

resource "aws_s3_bucket" "s3" {
  bucket = "skills-chart-bucket-${random_string.random.result}"
    
  tags = {
    Name = "skills-chart-bucket-${random_string.random.result}"
  }
}

resource "aws_s3_object" "app" {
  bucket = aws_s3_bucket.s3.id
  key    = "app/"
}

resource "aws_s3_object" "image" {
  bucket = aws_s3_bucket.s3.id
  key    = "images/"
}