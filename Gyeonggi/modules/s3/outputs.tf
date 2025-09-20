output "green_s3_bucket" {
  value = aws_s3_bucket.green.bucket
}

output "red_s3_bucket" {
  value = aws_s3_bucket.red.bucket
}