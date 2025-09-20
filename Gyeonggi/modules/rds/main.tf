resource "aws_security_group" "db" {
  name        = "wsi-RDS-SG"
  description = "wsi-RDS-SG"
  vpc_id      = var.app_vpc_id

  ingress {
    protocol   = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    from_port  = 10101
    to_port    = 10101
  }

  egress {
    protocol   = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    from_port  = 0
    to_port    = 0
  }

  tags = {
    Name = "wsi-RDS-SG"
  }
}

resource "aws_db_subnet_group" "db" {
  name = "ws25-rds-sg"
  subnet_ids = [
    var.app_protected_a_id,
    var.app_protected_c_id
  ]

  tags = {
    Name = "ws25-rds-sg"
  }
}

resource "aws_db_option_group" "db" {
  name                     = "ws25-rds-og"
  option_group_description = "ws25-rds-og"
  engine_name              = "mysql"
  major_engine_version     = "8.0"

  tags = {
    Name = "ws25-rds-og"
  }
}

resource "aws_rds_cluster_parameter_group" "db" {
  name        = "ws25-rds-cpg"
  description = "ws25-rds-cpg"
  family      = "aurora-mysql8.0"

  parameter {
    name  = "time_zone"
    value = "Asia/Seoul"
  }

  tags = {
    Name = "ws25-rds-cpg"
  }
}

resource "aws_db_parameter_group" "db" {
  name        = "ws25-rds-pg"
  description = "ws25-rds-pg"
  family      = "aurora-mysql8.0"

  tags = {
    Name = "ws25-rds-pg"
  }
}

resource "aws_rds_cluster" "db" {
  cluster_identifier          = "ws25-rdb-cluster"
  database_name               = "day1"
  availability_zones          = ["ap-northeast-2a", "ap-northeast-2c"]
  db_subnet_group_name        = aws_db_subnet_group.db.name
  vpc_security_group_ids      = [aws_security_group.db.id]
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.db.name
  db_instance_parameter_group_name = aws_db_parameter_group.db.name
  kms_key_id                  = var.kms_arn
  backtrack_window            = 10800
  backup_retention_period     = 34
  engine_version              = "8.0.mysql_aurora.3.08.2"
  enabled_cloudwatch_logs_exports  = ["audit", "error", "general", "instance"]
  engine                      = "aurora-mysql"
  master_username             = "admin"
  master_password             = "Skill53##"
  skip_final_snapshot         = true
  storage_encrypted           = true
  performance_insights_enabled = true
  port                        = 10101

  lifecycle {
    ignore_changes = [availability_zones]
  }

  tags = {
    Name = "ws25-rdb-cluster"
  }
}

resource "aws_rds_cluster_instance" "db" {
  count                   = 2
  cluster_identifier      = aws_rds_cluster.db.id
  db_subnet_group_name    = aws_db_subnet_group.db.name
  instance_class          = "db.t4g.medium"
  identifier              = "ws25-rdb-cluster-${count.index}"
  engine                  = "aurora-mysql"

  tags = {
    Name = "ws25-rdb-cluster-${count.index}"
  }
}