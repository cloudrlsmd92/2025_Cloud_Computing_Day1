data "aws_iam_policy_document" "assume_role_build" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["codebuild.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "build" {
  name               = "codebuild-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role_build.json
}

data "aws_iam_policy_document" "build" {
  statement {
    effect = "Allow"

    actions = [
      "logs:*",
      "s3:*",
      "ecr:*",
      "eks:*",
      "codeconnections:*",
      "secretsmanager:*"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "build" {
  role   = aws_iam_role.build.name
  policy = data.aws_iam_policy_document.build.json
}

resource "aws_codebuild_source_credential" "github" {
  server_type = "GITHUB"
  auth_type   = "PERSONAL_ACCESS_TOKEN"
  token       = var.github_access_token
}


resource "aws_codebuild_project" "green" {
  name          = "gj2025-app-green-build"
  service_role  = aws_iam_role.build.arn

  artifacts {
    type = "NO_ARTIFACTS"
  }

  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"
    privileged_mode             = true

    environment_variable {
      name      = "GITHUB_SECRETS"
      type      = "SECRETS_MANAGER"
      value     = "gj2025-github-token"
    }
  }

  logs_config {
    cloudwatch_logs {
      group_name  = "/gj2025/build/green"
      stream_name = "build_log"
    }
  }

  source {
    type      = "GITHUB"
    buildspec = "buildspec.yaml"
    location  = "https://github.com/${var.github_user}/gj2025-repository.git"

    auth {
      type     = "SECRETS_MANAGER"
      resource = var.github_secrets_manager_id
    }
  }

  tags = {
    Name = "gj2025-app-green-build"
  }
}

resource "aws_codebuild_project" "red" {
  name          = "gj2025-app-red-build"
  service_role  = aws_iam_role.build.arn

  artifacts {
    type = "NO_ARTIFACTS"
  }

  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"
    privileged_mode             = true

    environment_variable {
      name      = "GITHUB_SECRETS"
      type      = "SECRETS_MANAGER"
      value     = "gj2025-github-token"
    }
  }

  logs_config {
    cloudwatch_logs {
      group_name  = "/gj2025/build/red"
      stream_name = "build_log"
    }
  }

  source {
    type     = "GITHUB"
    buildspec = "buildspec.yaml"
    location = "https://github.com/${var.github_user}/gj2025-repository.git"
    
    auth {
      type     = "SECRETS_MANAGER"
      resource = var.github_secrets_manager_id
    }
  }

  tags = {
    Name = "gj2025-app-red-build"
  }
}