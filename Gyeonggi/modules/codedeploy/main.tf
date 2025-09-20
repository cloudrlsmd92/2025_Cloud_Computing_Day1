data "aws_iam_policy_document" "assume_codedeploy" {
  statement {
    effect = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["codedeploy.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "deploy" {
  name               = "codedeploy-role"
  assume_role_policy = data.aws_iam_policy_document.assume_codedeploy.json
}

data "aws_iam_policy_document" "deploy" {
  statement {
    effect = "Allow"
    actions = [
      "ecs:*",
      "elasticloadbalancing:*",
      "codedeploy:*",
      "s3:*",
      "cloudwatch:*"
    ]
    resources = ["*"]
  }

  statement {
    effect = "Allow"
    actions = ["iam:PassRole"]
    resources = ["*"]
    condition {
      test     = "StringLike"
      variable = "iam:PassedToService"
      values   = [
        "ecs-tasks.amazonaws.com",
        "codedeploy.amazonaws.com"
      ]
    }
  }
}

resource "aws_iam_role_policy" "deploy" {
  name   = "codedeploy-inline-policy"
  role   = aws_iam_role.deploy.id
  policy = data.aws_iam_policy_document.deploy.json
}


resource "aws_codedeploy_deployment_config" "deploy" {
  deployment_config_name = "ws25-cd-deploy-config"
  compute_platform       = "ECS"

  traffic_routing_config {
    type = "AllAtOnce"
  }
}

resource "aws_codedeploy_app" "green" {
  compute_platform = "ECS"
  name             = "ws25-cd-green-app"
}

resource "aws_codedeploy_deployment_group" "green" {
  app_name               = aws_codedeploy_app.green.name
  deployment_config_name = aws_codedeploy_deployment_config.deploy.deployment_config_name
  deployment_group_name  = "ws25-cd-green-dg"
  service_role_arn       = aws_iam_role.deploy.arn

  auto_rollback_configuration {
    enabled = true
    events  = ["DEPLOYMENT_FAILURE"]
  }

  blue_green_deployment_config {
    deployment_ready_option {
      action_on_timeout = "CONTINUE_DEPLOYMENT"
      wait_time_in_minutes = 0
    }

    terminate_blue_instances_on_deployment_success {
      action                           = "TERMINATE"
      termination_wait_time_in_minutes = 1
    }
  }

  deployment_style {
    deployment_option = "WITH_TRAFFIC_CONTROL"
    deployment_type   = "BLUE_GREEN"
  }

  ecs_service {
    cluster_name = var.ecs_cluster_name
    service_name = var.green_ecs_service_name
  }

  load_balancer_info {
    target_group_pair_info {
      prod_traffic_route {
        listener_arns = [var.app_alb_green_listener_arn]
      }

      target_group {
        name = var.app_alb_green_tg1_name
      }

      target_group {
        name = var.app_alb_green_tg2_name
      }
    }
  }
}

resource "aws_codedeploy_app" "red" {
  compute_platform = "ECS"
  name             = "ws25-cd-red-app"
}

resource "aws_codedeploy_deployment_group" "red" {
  app_name               = aws_codedeploy_app.red.name
  deployment_config_name = aws_codedeploy_deployment_config.deploy.deployment_config_name
  deployment_group_name  = "ws25-cd-red-dg"
  service_role_arn       = aws_iam_role.deploy.arn

  auto_rollback_configuration {
    enabled = true
    events  = ["DEPLOYMENT_FAILURE"]
  }

  blue_green_deployment_config {
    deployment_ready_option {
      action_on_timeout = "CONTINUE_DEPLOYMENT"
      wait_time_in_minutes = 0
    }

    terminate_blue_instances_on_deployment_success {
      action                           = "TERMINATE"
      termination_wait_time_in_minutes = 1
    }
  }

  deployment_style {
    deployment_option = "WITH_TRAFFIC_CONTROL"
    deployment_type   = "BLUE_GREEN"
  }

  ecs_service {
    cluster_name = var.ecs_cluster_name
    service_name = var.red_ecs_service_name
  }

  load_balancer_info {
    target_group_pair_info {
      prod_traffic_route {
        listener_arns = [var.app_alb_red_listener_arn]
      }

      target_group {
        name = var.app_alb_red_tg1_name
      }

      target_group {
        name = var.app_alb_red_tg2_name
      }
    }
  }
}