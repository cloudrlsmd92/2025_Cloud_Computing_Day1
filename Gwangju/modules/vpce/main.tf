resource "aws_security_group" "ep" {
  name   = "gj2025-hub-EP-SG"
  vpc_id = var.hub_vpc_id

  ingress {
    protocol    = "tcp"
    from_port   = 80
    to_port     = 80
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "gj2025-hub-EP-SG"
  }
}

resource "aws_vpc_endpoint_service" "app_nlb_service" {
  acceptance_required         = false
  network_load_balancer_arns = [var.app_nlb_arn]

  tags = {
    Name = "hub-to-app-ep-svc"
  }
}

resource "aws_vpc_endpoint" "hub_to_app" {
  vpc_id              = var.hub_vpc_id
  service_name        = aws_vpc_endpoint_service.app_nlb_service.service_name
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [var.hub_public_a_id, var.hub_public_b_id]
  security_group_ids  = [aws_security_group.ep.id]
  private_dns_enabled = false

  tags = {
    Name = "hub-to-app-ep"
  }
}
