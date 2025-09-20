resource "aws_security_group" "ep" {
  name = "ws25-EP-SG"
  vpc_id = var.app_vpc_id

  ingress {
    protocol = "tcp"
    cidr_blocks = ["10.200.0.0/16"]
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
    Name = "ws25-EP-SG"
  }
}

resource "aws_vpc_endpoint" "ecr-dkr" {
  vpc_id            = var.app_vpc_id
  service_name      = "com.amazonaws.ap-northeast-2.ecr.dkr"
  vpc_endpoint_type = "Interface"

  security_group_ids = [aws_security_group.ep.id]
  private_dns_enabled = true

  tags = {
    Name = "ws25-ecr-dkr-ep"
  }
}

resource "aws_vpc_endpoint_subnet_association" "ecr-dkr-private_a" {
  vpc_endpoint_id = aws_vpc_endpoint.ecr-dkr.id
  subnet_id  = var.app_private_a_id

  depends_on = [ aws_vpc_endpoint.ecr-dkr ]
}

resource "aws_vpc_endpoint_subnet_association" "ecr-dkr-private_b" {
  vpc_endpoint_id = aws_vpc_endpoint.ecr-dkr.id
  subnet_id  = var.app_private_b_id

  depends_on = [ aws_vpc_endpoint.ecr-dkr ]
}

resource "aws_vpc_endpoint_subnet_association" "ecr-dkr-private_c" {
  vpc_endpoint_id = aws_vpc_endpoint.ecr-dkr.id
  subnet_id  = var.app_private_c_id

  depends_on = [ aws_vpc_endpoint.ecr-dkr ]
}

resource "aws_vpc_endpoint" "ecr-api" {
  vpc_id            = var.app_vpc_id
  service_name      = "com.amazonaws.ap-northeast-2.ecr.api"
  vpc_endpoint_type = "Interface"

  security_group_ids = [aws_security_group.ep.id]
  private_dns_enabled = true

  tags = {
    Name = "ws25-ecr-api-ep"
  }
}

resource "aws_vpc_endpoint_subnet_association" "ecr-api-private_a" {
  vpc_endpoint_id = aws_vpc_endpoint.ecr-api.id
  subnet_id  = var.app_private_a_id

  depends_on = [ aws_vpc_endpoint.ecr-api ]
}

resource "aws_vpc_endpoint_subnet_association" "ecr-api-private_b" {
  vpc_endpoint_id = aws_vpc_endpoint.ecr-api.id
  subnet_id  = var.app_private_b_id

  depends_on = [ aws_vpc_endpoint.ecr-api ]
}

resource "aws_vpc_endpoint_subnet_association" "ecr-api-private_c" {
  vpc_endpoint_id = aws_vpc_endpoint.ecr-api.id
  subnet_id  = var.app_private_c_id

  depends_on = [ aws_vpc_endpoint.ecr-api ]
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = var.app_vpc_id
  service_name      = "com.amazonaws.ap-northeast-2.s3"
  vpc_endpoint_type = "Gateway"

  tags = {
    Name = "ws25-s3-ep"
  }
}

resource "aws_vpc_endpoint_route_table_association" "s3-private_a" {
  route_table_id  = var.app_private_a_rt_id
  vpc_endpoint_id = aws_vpc_endpoint.s3.id

  depends_on = [ aws_vpc_endpoint.s3 ]
}

resource "aws_vpc_endpoint_route_table_association" "s3-private_b" {
  route_table_id  = var.app_private_b_rt_id
  vpc_endpoint_id = aws_vpc_endpoint.s3.id

  depends_on = [ aws_vpc_endpoint.s3 ]
}

resource "aws_vpc_endpoint_route_table_association" "s3-private_c" {
  route_table_id  = var.app_private_c_rt_id
  vpc_endpoint_id = aws_vpc_endpoint.s3.id

  depends_on = [ aws_vpc_endpoint.s3 ]
}