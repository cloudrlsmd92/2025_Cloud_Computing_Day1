output "rds_username" {
  value = aws_rds_cluster.db.master_username
}

output "rds_password" {
  value = aws_rds_cluster.db.master_password
}

output "rds_endpoint" {
  value = aws_rds_cluster.db.endpoint
}

output "rds_port" {
  value = aws_rds_cluster.db.port
}