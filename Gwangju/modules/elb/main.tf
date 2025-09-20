resource "aws_lb" "hub_nlb" {
  name                             = "gj2025-app-external-nlb"
  internal                         = false
  load_balancer_type               = "network"
  enable_cross_zone_load_balancing = true
  subnets                          = [var.hub_public_a_id, var.hub_public_b_id]

  tags = {
    Name = "gj2025-app-external-nlb"
  }
}

resource "aws_lb_target_group" "hub_nlb" {
  name                 = "gj2025-app-external-nlb-tg"
  port                 = 80
  protocol             = "TCP"
  target_type          = "ip"
  vpc_id               = var.hub_vpc_id
  deregistration_delay = 30

  health_check {
    protocol            = "TCP"
    interval            = 5
    timeout             = 2
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = {
    Name = "gj2025-app-external-nlb-tg"
  }
}

resource "aws_lb_listener" "hub_nlb_listener" {
  load_balancer_arn = aws_lb.hub_nlb.arn
  port              = 80
  protocol          = "TCP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.hub_nlb.arn
  }
}

resource "aws_lb" "app_nlb" {
  name                             = "gj2025-app-internal-nlb"
  internal                         = true
  load_balancer_type               = "network"
  enable_cross_zone_load_balancing = true
  subnets                          = [var.app_private_a_id, var.app_private_b_id]

  tags = {
    Name = "gj2025-app-internal-nlb"
  }
}

resource "aws_lb_target_group" "app_nlb" {
  name                 = "gj2025-app-internal-nlb-tg"
  port                 = 80
  protocol             = "TCP"
  target_type          = "alb"
  vpc_id               = var.app_vpc_id
  deregistration_delay = 30

  health_check {
    path                = "/health"
    port                = 80
    interval            = 5
    timeout             = 2
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = {
    Name = "gj2025-app-internal-nlb-tg"
  }
}

resource "aws_lb_listener" "app_nlb_listener" {
  load_balancer_arn = aws_lb.app_nlb.arn
  port              = 80
  protocol          = "TCP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app_nlb.arn
  }
}

data "aws_network_interface" "vpce_enis" {
  for_each = local.eni_map
  id       = each.value
}

resource "aws_lb_target_group_attachment" "vpce_targets" {
  for_each         = data.aws_network_interface.vpce_enis
  target_group_arn = aws_lb_target_group.hub_nlb.arn
  target_id        = each.value.private_ip
  port             = 80
}

resource "aws_security_group" "app_alb" {
  name = "gj2025-app-ALB-SG"
  vpc_id = var.app_vpc_id

  ingress {
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    from_port = "80"
    to_port = "80"
  }

  egress {
    protocol   = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    from_port  = 0
    to_port    = 0
  }

    tags = {
    Name = "gj2025-app-ALB-SG"
  }
}

resource "aws_lb" "hub_nlb_argo" {
  name                             = "gj2025-argo-external-nlb"
  internal                         = false
  load_balancer_type               = "network"
  enable_cross_zone_load_balancing = true
  subnets                          = [var.hub_public_a_id, var.hub_public_b_id]

  tags = {
    Name = "gj2025-argo-external-nlb"
  }
}

resource "aws_lb_target_group" "hub_nlb_argo" {
  name                 = "gj2025-argo-external-nlb-tg"
  port                 = 80
  protocol             = "TCP"
  target_type          = "ip"
  vpc_id               = var.hub_vpc_id
  deregistration_delay = 30

  health_check {
    protocol            = "TCP"
    interval            = 5
    timeout             = 2
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = {
    Name = "gj2025-app-external-nlb-tg"
  }
}

resource "aws_lb_listener" "hub_nlb_listener_argo" {
  load_balancer_arn = aws_lb.hub_nlb_argo.arn
  port              = 80
  protocol          = "TCP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.hub_nlb_argo.arn
  }
}
