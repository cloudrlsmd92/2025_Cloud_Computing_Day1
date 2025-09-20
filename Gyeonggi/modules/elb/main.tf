resource "aws_security_group" "app_alb" {
  name        = "ws25-app-ALB-SG"
  description = "ws25-app-ALB-SG"
  vpc_id      = var.app_vpc_id

  ingress {
    protocol   = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    from_port  = 80
    to_port    = 80
  }

  ingress {
    protocol   = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    from_port  = 8080
    to_port    = 8080
  }

  ingress {
    protocol   = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    from_port  = 8081
    to_port    = 8081
  }

  egress {
    protocol   = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    from_port  = 0
    to_port    = 0
  }

  tags = {
    Name = "ws25-app-ALB-SG"
  }
}

resource "aws_lb" "hub_nlb" {
  name                             = "ws25-hub-nlb"
  internal                         = false
  load_balancer_type               = "network"
  enable_cross_zone_load_balancing = true
  subnets                          = [var.hub_public_a_id, var.hub_public_c_id]

  tags = {
    Name = "ws25-hub-nlb"
  }
}

resource "aws_lb_target_group" "hub_nlb" {
  name                 = "ws25-hub-nlb-tg"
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
    Name = "ws25-hub-nlb-tg"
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
  name                             = "ws25-app-nlb"
  internal                         = true
  load_balancer_type               = "network"
  enable_cross_zone_load_balancing = true

  subnet_mapping {
    subnet_id                      = var.app_private_a_id
    private_ipv4_address           = "10.200.20.10"
  }

  subnet_mapping {
    subnet_id                      = var.app_private_b_id
    private_ipv4_address           = "10.200.21.10"
  }

  subnet_mapping {
    subnet_id                      = var.app_private_c_id
    private_ipv4_address           = "10.200.22.10"
  }

  tags = {
    Name = "ws25-app-nlb"
  }
}

resource "aws_lb_target_group" "app_nlb" {
  name        = "ws25-app-nlb-tg"
  port        = 80
  protocol    = "TCP"
  target_type = "alb"
  vpc_id      = var.app_vpc_id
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
      Name = "ws25-app-nlb-tg"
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

resource "aws_lb_target_group_attachment" "app_nlb_to_app_alb" {
  target_group_arn = aws_lb_target_group.app_nlb.arn
  target_id        = aws_lb.app_alb.arn
  port             = aws_lb_listener.app_alb_default.port

  depends_on = [ 
    aws_lb.app_nlb,
    aws_lb_target_group.app_nlb,
    aws_lb.app_alb,
    aws_lb_listener.app_alb_default,
   ]
}

resource "aws_lb" "app_alb" {
  name                             = "ws25-app-alb"
  internal                         = true
  load_balancer_type               = "application"
  security_groups                  = [aws_security_group.app_alb.id]
  subnets                          = [var.app_private_a_id, var.app_private_b_id, var.app_private_c_id]
  
  tags = {
      Name = "ws25-app-alb"
  } 
}

resource "aws_alb_target_group" "app_alb_green_tg1" {
  name     = "ws25-app-alb-green-tg1"
  port     = 8080
  protocol = "HTTP"
  target_type = "ip"
  vpc_id   = var.app_vpc_id
  deregistration_delay = 30

  health_check {
    path = "/health"
    port = 8080
    timeout = 2
    interval = 5
    unhealthy_threshold = 2
    healthy_threshold = 2
  }

  tags = {
      Name = "ws25-app-alb-green-tg1"
  }
}

resource "aws_alb_target_group" "app_alb_green_tg2" {
  name     = "ws25-app-alb-green-tg2"
  port     = 8080
  protocol = "HTTP"
  target_type = "ip"
  vpc_id   = var.app_vpc_id
  deregistration_delay = 30

  health_check {
    path = "/health"
    port = 8080
    timeout = 2
    interval = 5
    unhealthy_threshold = 2
    healthy_threshold = 2
  }

  tags = {
      Name = "ws25-app-alb-green-tg2"
  }
}

resource "aws_alb_target_group" "app_alb_red_tg1" {
  name     = "ws25-app-alb-red-tg1"
  port     = 8080
  protocol = "HTTP"
  target_type = "ip"
  vpc_id   = var.app_vpc_id
  deregistration_delay = 30

  health_check {
    path = "/health"
    port = 8080
    timeout = 2
    interval = 5
    unhealthy_threshold = 2
    healthy_threshold = 2
  }

  tags = {
      Name = "ws25-app-alb-red-tg1"
  }
}

resource "aws_alb_target_group" "app_alb_red_tg2" {
  name     = "ws25-app-alb-red-tg2"
  port     = 8080
  protocol = "HTTP"
  target_type = "ip"
  vpc_id   = var.app_vpc_id
  deregistration_delay = 30

  health_check {
    path = "/health"
    port = 8080
    timeout = 2
    interval = 5
    unhealthy_threshold = 2
    healthy_threshold = 2
  }

  tags = {
      Name = "ws25-app-alb-red-tg2"
  }
}

resource "aws_lb_listener" "app_alb_default" {
  load_balancer_arn = aws_lb.app_alb.arn
  port              = "80"
  protocol          = "HTTP"


  default_action {
    type = "forward"

    forward {
      target_group {
        arn    = aws_alb_target_group.app_alb_green_tg1.arn
        weight = 50
      }

      target_group {
        arn    = aws_alb_target_group.app_alb_red_tg1.arn
        weight = 50
      }
    }
  }
}

resource "aws_lb_listener" "app_alb_green" {
  load_balancer_arn = aws_lb.app_alb.arn
  port              = "8080"
  protocol          = "HTTP"


  default_action {
    type = "forward"

    forward {
      target_group {
        arn    = aws_alb_target_group.app_alb_green_tg1.arn
        weight = 100
      }

      target_group {
        arn    = aws_alb_target_group.app_alb_green_tg2.arn
        weight = 0
      }
    }
  }
}

resource "aws_lb_listener" "app_alb_red" {
  load_balancer_arn = aws_lb.app_alb.arn
  port              = "8081"
  protocol          = "HTTP"


  default_action {
    type = "forward"

    forward {
      target_group {
        arn    = aws_alb_target_group.app_alb_red_tg1.arn
        weight = 100
      }

      target_group {
        arn    = aws_alb_target_group.app_alb_red_tg2.arn
        weight = 0
      }
    }
  }
}

resource "aws_lb_listener_rule" "green" {
  listener_arn = aws_lb_listener.app_alb_default.arn
  priority     = 1

  action {
    type             = "forward"

    forward {
      target_group {
        arn    = aws_alb_target_group.app_alb_green_tg1.arn
        weight = 100
      }

      target_group {
        arn    = aws_alb_target_group.app_alb_green_tg2.arn
        weight = 0
      }
    }
  }

  condition {
    path_pattern {
      values = ["/green"]
    }
  }
}

resource "aws_lb_listener_rule" "red" {
  listener_arn = aws_lb_listener.app_alb_default.arn
  priority     = 2

  action {
    type             = "forward"

    forward {
      target_group {
        arn    = aws_alb_target_group.app_alb_red_tg1.arn
        weight = 100
      }

      target_group {
        arn    = aws_alb_target_group.app_alb_red_tg2.arn
        weight = 0
      }
    }
  }

  condition {
    path_pattern {
      values = ["/red"]
    }
  }
}

resource "aws_lb_listener_rule" "health" {
  listener_arn = aws_lb_listener.app_alb_default.arn
  priority     = 3

  action {
    type             = "forward"
    
    forward {
      target_group {
        arn          = aws_alb_target_group.app_alb_green_tg1.arn
        weight        = 50
      }

      target_group {
        arn          = aws_alb_target_group.app_alb_red_tg1.arn
        weight        = 50
      }

      target_group {
        arn           = aws_alb_target_group.app_alb_green_tg2.arn
        weight        = 50
      }

      target_group {
        arn           = aws_alb_target_group.app_alb_red_tg2.arn
        weight        = 50
      }
    }
  }

  condition {
    path_pattern {
      values = ["/health"]
    }
  }
}

resource "aws_lb_listener_rule" "error" {
  listener_arn = aws_lb_listener.app_alb_default.arn
  priority     = 4

  action {
    type = "fixed-response"
    fixed_response {
      content_type = "text/html"
      status_code  = "500"
      message_body = "<center><h1>500 Internal Server Error</h1></center>"
    }
  }

  condition {
    path_pattern {
      values = ["/error"]
    }
  }

  condition {
    http_request_method {
      values = ["GET"]
    }
  }
}

resource "aws_lb_listener_rule" "not_found" {
  listener_arn = aws_lb_listener.app_alb_default.arn
  priority     = 5

  action {
    type = "fixed-response"
    fixed_response {
      content_type = "text/html"
      status_code  = "404"
      message_body = "<center><h1>404 Not Found</h1></center>"
    }
  }

  condition {
    path_pattern {
      values = ["*"]
    }
  }
}