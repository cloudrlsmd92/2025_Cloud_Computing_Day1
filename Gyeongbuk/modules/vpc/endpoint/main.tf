resource "aws_security_group" "app_ep" {
  name = "skills-app-EP-SG"
  vpc_id = var.app_vpc_id
  ingress {
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    from_port = "443"
    to_port = "443"
  }
  egress {
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    from_port = "0"
    to_port = "0"
  }
    tags = {
    Name = "skills-app-EP-SG"
  }
}

resource "aws_vpc_endpoint" "app_ecr-dkr" {
  vpc_id            = var.app_vpc_id
  service_name      = "com.amazonaws.ap-northeast-2.ecr.dkr"
  vpc_endpoint_type = "Interface"

  security_group_ids = [aws_security_group.app_ep.id]
  private_dns_enabled = true

  tags = {
    Name = "skills-app-ecr-dkr-ep"
  }
}

resource "aws_vpc_endpoint_subnet_association" "app_ecr-dkr-private_a" {
  vpc_endpoint_id = aws_vpc_endpoint.app_ecr-dkr.id
  subnet_id  = var.app_private_a_id
}

resource "aws_vpc_endpoint_subnet_association" "app_ecr-dkr-private_b" {
  vpc_endpoint_id = aws_vpc_endpoint.app_ecr-dkr.id
  subnet_id  = var.app_private_b_id
}

resource "aws_vpc_endpoint" "app_s3" {
  vpc_id            = var.app_vpc_id
  service_name      = "com.amazonaws.ap-northeast-2.s3"
  vpc_endpoint_type = "Gateway"

  tags = {
    Name = "skills-app-s3-ep"
  }
}

resource "aws_vpc_endpoint_route_table_association" "app_s3-private_a" {
  route_table_id  = var.app_private_a_rt_id
  vpc_endpoint_id = aws_vpc_endpoint.app_s3.id
}

resource "aws_vpc_endpoint_route_table_association" "app_s3-private_b" {
  route_table_id  = var.app_private_b_rt_id
  vpc_endpoint_id = aws_vpc_endpoint.app_s3.id
}