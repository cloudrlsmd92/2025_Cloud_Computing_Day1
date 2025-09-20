resource "random_string" "random" {
  length  = 3
  upper   = false
  lower   = false
  numeric = true
  special = false
}

resource "aws_security_group" "ecs" {
  name        = "ws25-app-ECS-SG"
  description = "ws25-app-ECS-SG"
  vpc_id      = var.app_vpc_id

  ingress {
    protocol   = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    from_port  = 22
    to_port    = 22
  }

  ingress {
    protocol   = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    from_port  = 32768
    to_port    = 65535
  }

  ingress {
    protocol   = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    from_port  = 8080
    to_port    = 8080
  }

  egress {
    protocol   = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    from_port  = 0
    to_port    = 0
  }

  tags = {
    Name = "ws25-app-ECS-SG"
  }
}

resource "aws_iam_role" "exec_role" {
  name = "ecs-task-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action = "sts:AssumeRole",
      Effect = "Allow",
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "exec" {
  role       = aws_iam_role.exec_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role_policy_attachment" "cw" {
  role       = aws_iam_role.exec_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchFullAccess"
}

data "aws_iam_policy_document" "secret_policy" {
  statement {
    sid     = "VisualEditor0"
    effect  = "Allow"

    actions = [
      "secretsmanager:GetResourcePolicy",
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret",
      "secretsmanager:ListSecretVersionIds"
    ]

    resources = ["*"]
  }

  statement {
    effect  = "Allow"

    actions = [
      "kms:Decrypt"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "deploy" {
  name   = "secrets-policy"
  role   = aws_iam_role.exec_role.id
  policy = data.aws_iam_policy_document.secret_policy.json
}

resource "aws_iam_role" "task_role" {
  name = "ecs-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action = "sts:AssumeRole",
      Effect = "Allow",
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ecs" {
  role       = aws_iam_role.task_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEC2ContainerServiceforEC2Role"
}

resource "aws_iam_role" "ecs_ec2" {
  name = "ecs-ec2-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action = "sts:AssumeRole",
      Effect = "Allow",
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_ec2" {
  role       = aws_iam_role.ecs_ec2.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEC2ContainerServiceforEC2Role"
}

resource "aws_iam_role_policy" "ecs_ec2" {
  name   = "secrets-policy"
  role   = aws_iam_role.ecs_ec2.id
  policy = data.aws_iam_policy_document.secret_policy.json
}

resource "aws_iam_instance_profile" "ecs" {
  name = "ecs-profile"
  role = aws_iam_role.ecs_ec2.name
}

resource "aws_ecs_cluster" "ecs" {
  name = "ws25-ecs-cluster"

  setting {
    name  = "containerInsights"
    value = "enhanced"
  }

  configuration {
    managed_storage_configuration {
      kms_key_id = var.kms_arn
    }
  }

  tags = {
    Name = "ws25-ecs-cluster"
  }
}

resource "aws_ecs_task_definition" "green_td" {
  family                   = "ws25-ecs-green-taskdef"
  network_mode             = "awsvpc"
  requires_compatibilities = ["EC2"]
  cpu                      = 1024
  memory                   = 1024
  execution_role_arn       = aws_iam_role.exec_role.arn
  task_role_arn            = aws_iam_role.task_role.arn
  
  container_definitions = templatefile("${path.module}/../../src/ecs/taskdef/green_taskdef.json", {
    firelens_ecr_url        = var.firelens_ecr_url
    green_ecr_url           = var.green_ecr_url
    db_secrets_manager_arn  = var.db_secrets_manager_arn
    region                  = data.aws_region.caller.name
  })
}

resource "aws_ecs_task_definition" "red_td" {
  family                   = "ws25-ecs-red-taskdef"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = 512
  memory                   = 1024
  execution_role_arn       = aws_iam_role.exec_role.arn
  task_role_arn            = aws_iam_role.task_role.arn

  container_definitions = templatefile("${path.module}/../../src/ecs/taskdef/red_taskdef.json", {
    firelens_ecr_url        = var.firelens_ecr_url
    red_ecr_url             = var.red_ecr_url
    db_secrets_manager_arn = var.db_secrets_manager_arn
    region                 = data.aws_region.caller.name
  })
}

resource "aws_ecs_service" "green" {
  name            = "ws25-ecs-green"
  cluster         = aws_ecs_cluster.ecs.id
  task_definition = aws_ecs_task_definition.green_td.arn
  launch_type     = "EC2"
  desired_count   = 3
  health_check_grace_period_seconds = 0
  deployment_maximum_percent = 200
  deployment_minimum_healthy_percent = 100
  force_new_deployment = true
  availability_zone_rebalancing = "ENABLED"

  network_configuration {
    subnets = [var.app_private_a_id, var.app_private_b_id, var.app_private_c_id]
    security_groups = [aws_security_group.ecs.id]
    assign_public_ip = false
  }

  ordered_placement_strategy {
    type  = "spread"
    field = "attribute:ecs.availability-zone"
  }

  load_balancer {
    target_group_arn = var.app_alb_green_tg1_arn
    container_name   = "ws25-green-cnt"
    container_port   = 8080
  }

  deployment_controller {
    type = "CODE_DEPLOY"
  }

  lifecycle {
    ignore_changes = [task_definition, desired_count, load_balancer]
  }
}

resource "aws_ecs_service" "red" {
  name            = "ws25-ecs-red"
  cluster         = aws_ecs_cluster.ecs.id
  task_definition = aws_ecs_task_definition.red_td.arn
  launch_type     = "FARGATE"
  desired_count   = 3
  health_check_grace_period_seconds = 0
  deployment_maximum_percent = 200
  deployment_minimum_healthy_percent = 100
  force_new_deployment = true
  availability_zone_rebalancing = "ENABLED"

  network_configuration {
    subnets = [var.app_private_a_id, var.app_private_b_id, var.app_private_c_id]
    security_groups = [aws_security_group.ecs.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.app_alb_red_tg1_arn
    container_name   = "ws25-red-cnt"
    container_port   = 8080
  }

  deployment_controller {
    type = "CODE_DEPLOY"
  }

  lifecycle {
    ignore_changes = [task_definition, desired_count, load_balancer]
  }
}

resource "aws_instance" "ecs_instance_green_a" {
  ami                         = data.aws_ami.ecs_optimized.id
  subnet_id                   = var.app_private_a_id
  instance_type               = "t3.medium"
  key_name                    = "ws25"
  vpc_security_group_ids      = [aws_security_group.ecs.id]
  associate_public_ip_address = false
  iam_instance_profile        = aws_iam_instance_profile.ecs.name

  user_data = <<-EOF
    #!/bin/bash
    echo ECS_CLUSTER=${aws_ecs_cluster.ecs.name} >> /etc/ecs/ecs.config
  EOF

  lifecycle {
    ignore_changes = [ami]
  }

  tags = {
    Name = "ws25-ecs-container-green"
  }
}

resource "aws_instance" "ecs_instance_green_b" {
  ami                         = data.aws_ami.ecs_optimized.id
  subnet_id                   = var.app_private_b_id
  instance_type               = "t3.medium"
  key_name                    = "ws25"
  vpc_security_group_ids      = [aws_security_group.ecs.id]
  associate_public_ip_address = false
  iam_instance_profile        = aws_iam_instance_profile.ecs.name

  user_data = <<-EOF
    #!/bin/bash
    echo ECS_CLUSTER=${aws_ecs_cluster.ecs.name} >> /etc/ecs/ecs.config
  EOF

  lifecycle {
    ignore_changes = [ami]
  }

  tags = {
    Name = "ws25-ecs-container-green"
  }
}

resource "aws_instance" "ecs_instance_green_c" {
  ami                         = data.aws_ami.ecs_optimized.id
  subnet_id                   = var.app_private_c_id
  instance_type               = "t3.medium"
  vpc_security_group_ids      = [aws_security_group.ecs.id]
  key_name                    = "ws25"
  associate_public_ip_address = false
  iam_instance_profile        = aws_iam_instance_profile.ecs.name

  user_data = <<-EOF
    #!/bin/bash
    echo ECS_CLUSTER=${aws_ecs_cluster.ecs.name} >> /etc/ecs/ecs.config
  EOF

  lifecycle {
    ignore_changes = [ami]
  }

  tags = {
    Name = "ws25-ecs-container-green"
  }
}