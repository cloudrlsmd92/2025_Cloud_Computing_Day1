resource "aws_security_group" "db" {
  name        = "gj2025-RDS-SG"
  description = "gj2025-RDS-SG"
  vpc_id      = var.app_vpc_id

  ingress {
    protocol   = "tcp"
    security_groups = [aws_security_group.db-proxy.id]
    from_port  = 3309
    to_port    = 3309
  }

  egress {
    protocol   = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    from_port  = 0
    to_port    = 0
  }

  tags = {
    Name = "gj2025-RDS-SG"
  }
}

resource "aws_security_group" "db-proxy" {
  name        = "gj2025-RDS-Proxy-SG"
  description = "gj2025-RDS-Proxy-SG"
  vpc_id      = var.app_vpc_id

  ingress {
    protocol   = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    from_port  = 3306
    to_port    = 3306
  }

  egress {
    protocol   = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    from_port  = 0
    to_port    = 0
  }

  tags = {
    Name = "gj2025-RDS-Proxy-SG"
  }
}

resource "aws_db_subnet_group" "db" {
  name = "gj2025-rds-sg"
  subnet_ids = [
    var.app_protected_a_id,
    var.app_protected_b_id
  ]

  tags = {
    Name = "gj2025-rds-sg"
  }
}

resource "aws_db_option_group" "db" {
  name                     = "gj2025-rds-og"
  option_group_description = "gj2025-rds-og"
  engine_name              = "mysql"
  major_engine_version     = "8.0"

  tags = {
    Name = "gj2025-rds-og"
  }
}

resource "aws_db_parameter_group" "db" {
  name                    = "gj2025-rds-pg"
  description             = "gj2025-rds-pg"
  family                  = "mysql8.0"

  tags = {
    Name = "gj2025-rds-pg"
  }
}

resource "aws_db_instance" "db" {
  identifier             = "gj2025-db-instance"
  allocated_storage      = 20
  storage_type           = "gp3"
  engine                 = "mysql"
  db_name                = "day1"
  engine_version         = "8.0"
  instance_class         = "db.t3.medium"
  username               = "admin"
  password               = "Skills53#$%"
  port                   = 3309
  kms_key_id             = var.rds_kms_arn
  skip_final_snapshot    = true
  multi_az               = true
  storage_encrypted      = true
  publicly_accessible    = false
  # deletion_protection    = true
  deletion_protection    = false
  db_subnet_group_name   = aws_db_subnet_group.db.name
  option_group_name      = aws_db_option_group.db.name
  parameter_group_name   = aws_db_parameter_group.db.name
  vpc_security_group_ids = [aws_security_group.db.id]
  enabled_cloudwatch_logs_exports  = ["audit", "error", "general"]
}

resource "aws_db_proxy" "db" {
  name                   = "gj2025-rds-proxy"
  engine_family          = "MYSQL"
  role_arn               = aws_iam_role.db.arn
  vpc_security_group_ids = [aws_security_group.db-proxy.id]
  vpc_subnet_ids         = [
    var.app_protected_a_id,
    var.app_protected_b_id
  ]

  auth {
    auth_scheme = "SECRETS"
    iam_auth    = "DISABLED"
    secret_arn  = var.db_proxy_secrets_manager_arn
  }

  depends_on = [
    aws_db_instance.db,
    aws_iam_role.db,
  ]

  tags = {
    Name = "gj2025-rds-proxy"
  }
}

resource "aws_db_proxy_default_target_group" "db" {
  db_proxy_name = aws_db_proxy.db.name

  connection_pool_config {
    connection_borrow_timeout    = 300
    max_connections_percent      = 100
    session_pinning_filters      = []
  }
}

resource "aws_db_proxy_target" "rds_proxy" {
  db_instance_identifier = aws_db_instance.db.identifier
  db_proxy_name          = aws_db_proxy.db.name
  target_group_name      = aws_db_proxy_default_target_group.db.name
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id        = var.db_secrets_manager_id
  secret_string    = jsonencode({
    "DB_USER"      = aws_db_instance.db.username,
    "DB_PASSWD"    = aws_db_instance.db.password,
    "DB_URL"       = "${aws_db_proxy.db.endpoint}:3306"
  })
}

resource "aws_secretsmanager_secret_version" "db-proxy" {
  secret_id        = var.db_proxy_secrets_manager_id
  secret_string    = jsonencode({
    "username"     = aws_db_instance.db.username,
    "password"     = aws_db_instance.db.password
  })
}

resource "aws_iam_role" "db" {
  name = "rds-proxy-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = "sts:AssumeRole",
        Effect = "Allow",
        Principal = {
          Service = "rds.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "db" {
  name   = "rds-proxy-policy"
  role   = aws_iam_role.db.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ],
        Effect   = "Allow",
        Resource = "${var.db_proxy_secrets_manager_arn}"
      },
      {
        Action = [
          "rds-db:connect"
        ],
        Effect   = "Allow",
        Resource = "*"
      },
      {
        Action = [
          "kms:Decrypt"
        ],
        Effect   = "Allow",
        Resource = "*"
      }
    ]
  })
}