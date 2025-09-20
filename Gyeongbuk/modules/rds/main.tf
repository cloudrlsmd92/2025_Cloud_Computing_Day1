resource "aws_security_group" "db" {
  name        = "skills-app-RDS-SG"
  description = "skills-app-RDS-SG"
  vpc_id      = var.app_vpc_id

  ingress {
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 3306
    to_port     = 3306
  }

  egress {
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 0
    to_port     = 0
  }

  tags = {
    Name = "skills-app-RDS-SG"
  }
}

resource "aws_db_subnet_group" "db" {
  name       = "skills-db-sg"
  subnet_ids = [
    var.app_protected_a_id,
    var.app_protected_b_id
  ]

  tags = {
    Name = "skills-db-sg"
  }
}

resource "aws_rds_cluster_parameter_group" "db" {
  name        = "skills-db-cpg"
  description = "skills-db-cpg"
  family      = "aurora-mysql8.0"

  parameter {
    name  = "time_zone"
    value = "Asia/Seoul"
  }

  tags = {
    Name = "skills-db-cpg"
  }
}

resource "aws_db_parameter_group" "db" {
  name        = "skills-db-pg"
  description = "skills-db-pg"
  family      = "aurora-mysql8.0"

  tags = {
    Name = "skills-db-pg"
  }
}

resource "aws_rds_cluster" "db" {
  cluster_identifier              = "skills-db-cluster"
  database_name                   = "day1"
  availability_zones              = ["ap-northeast-2a", "ap-northeast-2b"]
  db_subnet_group_name            = aws_db_subnet_group.db.name
  vpc_security_group_ids          = [aws_security_group.db.id]
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.db.name
  enabled_cloudwatch_logs_exports = ["audit", "error", "general", "slowquery"]
  engine                          = "aurora-mysql"
  backtrack_window                = 14400
  master_username                 = "admin"
  master_password                 = "Skill53##"
  skip_final_snapshot             = true
  storage_encrypted               = true
  port                            = 3306

  tags = {
    Name = "wsc-db-cluster"
  }
}

resource "aws_rds_cluster_instance" "db" {
  count                   = 1
  cluster_identifier      = aws_rds_cluster.db.id
  db_subnet_group_name    = aws_db_subnet_group.db.name
  db_parameter_group_name = aws_db_parameter_group.db.name
  instance_class          = "db.t3.medium"
  identifier              = "skills-db-instance"
  engine                  = "aurora-mysql"

  tags = {
    Name = "skills-db-instance"
  }
}