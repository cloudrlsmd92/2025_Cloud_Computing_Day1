resource "aws_vpc" "app" {
  cidr_block = "10.200.0.0/16"

  enable_dns_hostnames = true
  enable_dns_support = true

  tags = {
    Name = "ws25-app-vpc"
  }
}

resource"aws_internet_gateway" "app" {
  vpc_id = aws_vpc.app.id

  tags = {
    Name = "ws25-app-igw"
  }
}

resource "aws_route_table" "app_public" {
  vpc_id = aws_vpc.app.id

  tags = {
    Name = "ws25-app-pub-rt"
  }
}
 
resource "aws_route" "app_public" {
  route_table_id = aws_route_table.app_public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.app.id
}

resource "aws_subnet" "app_public_a" {
  vpc_id = aws_vpc.app.id
  cidr_block = "10.200.10.0/24"
  availability_zone = "ap-northeast-2a"
  map_public_ip_on_launch = true

  tags = {
    Name = "ws25-app-pub-a"
  }
}

resource "aws_subnet" "app_public_b" {
  vpc_id = aws_vpc.app.id
  cidr_block = "10.200.11.0/24"
  availability_zone = "ap-northeast-2b"
  map_public_ip_on_launch = true

  tags = {
    Name = "ws25-app-pub-b"
  }
}

resource "aws_subnet" "app_public_c" {
  vpc_id = aws_vpc.app.id
  cidr_block = "10.200.12.0/24"
  availability_zone = "ap-northeast-2c"
  map_public_ip_on_launch = true

  tags = {
    Name = "ws25-app-pub-c"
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

resource "aws_route_table_association" "app_public_c" {
  subnet_id = aws_subnet.app_public_c.id
  route_table_id = aws_route_table.app_public.id
}

resource "aws_eip" "app_private_a" {
}

resource "aws_eip" "app_private_c" {
}

resource "aws_nat_gateway" "app_private_a" {
  depends_on = [aws_internet_gateway.app]

  allocation_id = aws_eip.app_private_a.id
  subnet_id = aws_subnet.app_public_a.id

  tags = {
    Name = "ws25-app-ngw-a"
  }
}

resource "aws_nat_gateway" "app_private_c" {
  depends_on = [aws_internet_gateway.app]

  allocation_id = aws_eip.app_private_c.id
  subnet_id = aws_subnet.app_public_c.id

  tags = {
    Name = "ws25-app-ngw-c"
  }
}


resource "aws_route_table" "app_private_a" {
  vpc_id = aws_vpc.app.id

  tags = {
    Name = "ws25-app-pri-rt-a"
  }
}


resource "aws_route_table" "app_private_b" {
  vpc_id = aws_vpc.app.id

  tags = {
    Name = "ws25-app-pri-rt-b"
  }
}

resource "aws_route_table" "app_private_c" {
  vpc_id = aws_vpc.app.id

  tags = {
    Name = "ws25-app-pri-rt-c"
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
  nat_gateway_id = aws_nat_gateway.app_private_c.id
}

resource "aws_route" "app_private_c" {
  route_table_id = aws_route_table.app_private_c.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id = aws_nat_gateway.app_private_c.id
}

resource "aws_subnet" "app_private_a" {
  vpc_id = aws_vpc.app.id
  cidr_block = "10.200.20.0/24"
  availability_zone = "ap-northeast-2a"

  tags = {
    Name = "ws25-app-pri-a"
  }
}

resource "aws_subnet" "app_private_b" {
  vpc_id = aws_vpc.app.id
  cidr_block = "10.200.21.0/24"
  availability_zone = "ap-northeast-2b"

  tags = {
    Name = "ws25-app-pri-b"
  }
}

resource "aws_subnet" "app_private_c" {
  vpc_id = aws_vpc.app.id
  cidr_block = "10.200.22.0/24"
  availability_zone = "ap-northeast-2c"

  tags = {
    Name = "ws25-app-pri-c"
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

resource "aws_route_table_association" "app_private_c" {
  subnet_id = aws_subnet.app_private_c.id
  route_table_id = aws_route_table.app_private_c.id
}

resource "aws_route_table" "app_protected_a" {
  vpc_id = aws_vpc.app.id

  tags = {
    Name = "ws25-app-db-rt-a"
  }
}

resource "aws_route_table" "app_protected_c" {
  vpc_id = aws_vpc.app.id

  tags = {
    Name = "ws25-app-db-rt-c"
  }
}

resource "aws_subnet" "app_protected_a" {
  vpc_id = aws_vpc.app.id
  cidr_block = "10.200.30.0/24"
  availability_zone = "ap-northeast-2a"

  tags = {
    Name = "ws25-app-db-a"
  }
}

resource "aws_subnet" "app_protected_c" {
  vpc_id = aws_vpc.app.id
  cidr_block = "10.200.31.0/24"
  availability_zone = "ap-northeast-2c"

  tags = {
    Name = "ws25-app-db-c"
  }
}

resource "aws_route_table_association" "app_protected_a" {
  subnet_id = aws_subnet.app_protected_a.id
  route_table_id = aws_route_table.app_protected_a.id
}

resource "aws_route_table_association" "app_protected_c" {
  subnet_id = aws_subnet.app_protected_c.id
  route_table_id = aws_route_table.app_protected_c.id
}