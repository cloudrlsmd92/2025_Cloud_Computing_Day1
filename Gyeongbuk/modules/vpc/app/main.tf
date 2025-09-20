resource "aws_vpc" "app" {
  cidr_block = "192.168.0.0/16"

  enable_dns_hostnames = true
  enable_dns_support = true

  tags = {
    Name = "skills-app-vpc"
  }
}

resource"aws_internet_gateway" "app" {
  vpc_id = aws_vpc.app.id

  tags = {
    Name = "skills-app-igw"
  }
}

resource "aws_route_table" "app_public" {
  vpc_id = aws_vpc.app.id

  tags = {
    Name = "skills-app-rt"
  }
}
 
resource "aws_route" "app_public" {
  route_table_id = aws_route_table.app_public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.app.id
}

resource "aws_subnet" "app_public_a" {
  vpc_id = aws_vpc.app.id
  cidr_block = "192.168.0.0/24"
  availability_zone = "ap-northeast-2a"
  map_public_ip_on_launch = true

  tags = {
    Name = "skills-app-subnet-a"
  }
}

resource "aws_subnet" "app_public_b" {
  vpc_id = aws_vpc.app.id
  cidr_block = "192.168.1.0/24"
  availability_zone = "ap-northeast-2b"
  map_public_ip_on_launch = true

  tags = {
    Name = "skills-app-subnet-b"
  }
}

resource "aws_route_table_association" "app_public_a" {
  subnet_id = aws_subnet.app_public_a.id
  route_table_id = aws_route_table.app_public.id
}

resource "aws_route_table_association" "app_public_b" {
  subnet_id = aws_subnet.app_public_b.id
  route_table_id = aws_route_table.app_public.id
}

resource "aws_eip" "app_private_a" {
}

resource "aws_eip" "app_private_b" {
}

resource "aws_nat_gateway" "app_private_a" {
  depends_on = [aws_internet_gateway.app]

  allocation_id = aws_eip.app_private_a.id
  subnet_id = aws_subnet.app_public_a.id

  tags = {
    Name = "skills-app-natgw-a"
  }
}

resource "aws_nat_gateway" "app_private_b" {
  depends_on = [aws_internet_gateway.app]

  allocation_id = aws_eip.app_private_b.id
  subnet_id = aws_subnet.app_public_b.id

  tags = {
    Name = "skills-app-natgw-b"
  }
}

resource "aws_route_table" "app_private_a" {
  vpc_id = aws_vpc.app.id

  tags = {
    Name = "skills-workload-a-rtb"
  }
}

resource "aws_route_table" "app_private_b" {
  vpc_id = aws_vpc.app.id

  tags = {
    Name = "skills-workload-b-rtb"
  }
}

resource "aws_route" "app_private_a" {
  route_table_id = aws_route_table.app_private_a.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id = aws_nat_gateway.app_private_a.id
}

resource "aws_route" "app_private_b" {
  route_table_id = aws_route_table.app_private_b.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id = aws_nat_gateway.app_private_b.id
}

resource "aws_subnet" "app_private_a" {
  vpc_id = aws_vpc.app.id
  cidr_block = "192.168.2.0/24"
  availability_zone = "ap-northeast-2a"

  tags = {
    Name = "skills-workload-subnet-a"
  }
}

resource "aws_subnet" "app_private_b" {
  vpc_id = aws_vpc.app.id
  cidr_block = "192.168.3.0/24"
  availability_zone = "ap-northeast-2b"

  tags = {
    Name = "skills-workload-subnet-b"
  }
}

resource "aws_route_table_association" "app_private_a" {
  subnet_id = aws_subnet.app_private_a.id
  route_table_id = aws_route_table.app_private_a.id
}

resource "aws_route_table_association" "private_b" {
  subnet_id = aws_subnet.app_private_b.id
  route_table_id = aws_route_table.app_private_b.id
}

resource "aws_route_table" "app_protected" {
  vpc_id = aws_vpc.app.id

  tags = {
    Name = "skills-db-rtb"
  }
}

resource "aws_subnet" "app_protected_a" {
  vpc_id = aws_vpc.app.id
  cidr_block = "192.168.4.0/24"
  availability_zone = "ap-northeast-2a"

  tags = {
    Name = "skills-db-subnet-a"
  }
}

resource "aws_subnet" "app_protected_b" {
  vpc_id = aws_vpc.app.id
  cidr_block = "192.168.5.0/24"
  availability_zone = "ap-northeast-2b"

  tags = {
    Name = "skills-db-subnet-b"
  }
}

resource "aws_route_table_association" "app_protected_a" {
  subnet_id = aws_subnet.app_protected_a.id
  route_table_id = aws_route_table.app_protected.id
}

resource "aws_route_table_association" "app_protected_b" {
  subnet_id = aws_subnet.app_protected_b.id
  route_table_id = aws_route_table.app_protected.id
}