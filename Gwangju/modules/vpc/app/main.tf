resource "aws_vpc" "app" {
  cidr_block = "192.168.0.0/16"

  enable_dns_hostnames = true
  enable_dns_support = true

  tags = {
    Name = "gj2025-app-vpc"
  }
}

resource "aws_route_table" "app_private_a" {
  vpc_id = aws_vpc.app.id

  tags = {
    Name = "gj2025-app-private-rtb-a"
  }
}

resource "aws_route_table" "app_private_b" {
  vpc_id = aws_vpc.app.id

  tags = {
    Name = "gj2025-app-private-rtb-b"
  }
}

resource "aws_subnet" "app_private_a" {
  vpc_id = aws_vpc.app.id
  cidr_block = "192.168.0.0/24"
  availability_zone = "ap-northeast-2a"

  tags = {
    Name = "gj2025-app-private-subnet-a"
  }
}

resource "aws_subnet" "app_private_b" {
  vpc_id = aws_vpc.app.id
  cidr_block = "192.168.1.0/24"
  availability_zone = "ap-northeast-2b"

  tags = {
    Name = "gj2025-app-private-subnet-b"
  }
}

resource "aws_route_table_association" "app_private_a" {
  subnet_id = aws_subnet.app_private_a.id
  route_table_id = aws_route_table.app_private_a.id
}

resource "aws_route_table_association" "app_private_b" {
  subnet_id = aws_subnet.app_private_b.id
  route_table_id = aws_route_table.app_private_b.id
}

resource "aws_route_table" "app_protected_a" {
  vpc_id = aws_vpc.app.id

  tags = {
    Name = "gj2025-app-data-rtb-a"
  }
}

resource "aws_route_table" "app_protected_b" {
  vpc_id = aws_vpc.app.id

  tags = {
    Name = "gj2025-app-data-rtb-b"
  }
}

resource "aws_subnet" "app_protected_a" {
  vpc_id = aws_vpc.app.id
  cidr_block = "192.168.2.0/24"
  availability_zone = "ap-northeast-2a"

  tags = {
    Name = "gj2025-app-data-subnet-a"
  }
}

resource "aws_subnet" "app_protected_b" {
  vpc_id = aws_vpc.app.id
  cidr_block = "192.168.3.0/24"
  availability_zone = "ap-northeast-2b"

  tags = {
    Name = "gj2025-app-data-subnet-b"
  }
}

resource "aws_route_table_association" "app_protected_a" {
  subnet_id = aws_subnet.app_protected_a.id
  route_table_id = aws_route_table.app_protected_a.id
}

resource "aws_route_table_association" "app_protected_b" {
  subnet_id = aws_subnet.app_protected_b.id
  route_table_id = aws_route_table.app_protected_b.id
}