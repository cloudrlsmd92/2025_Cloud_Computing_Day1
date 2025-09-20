data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["vpc-flow-logs.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "role" {
    name               = "traffic-logs"
    assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

data "aws_iam_policy_document" "policy" {
  statement {
    effect = "Allow"

    actions = ["logs:*"]

    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "role_policy" {
  name   = "traffic-logs"
  role   = aws_iam_role.role.id
  policy = data.aws_iam_policy_document.policy.json
}

resource "aws_flow_log" "hub" {
  iam_role_arn         = aws_iam_role.role.arn
  log_destination      = var.hub_log_group_arn
  traffic_type         = "ALL"
  vpc_id               = var.hub_vpc_id

  tags = {
     Name = "hub-vpc-logs"
  }
}

resource "aws_flow_log" "app" {
  iam_role_arn         = aws_iam_role.role.arn
  log_destination      = var.app_log_group_arn
  traffic_type         = "ALL"
  vpc_id               = var.app_vpc_id

  tags = {
     Name = "app-vpc-logs"
  }
}
