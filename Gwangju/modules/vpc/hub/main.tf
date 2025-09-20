resource "aws_vpc" "hub" {
  cidr_block = "10.0.0.0/16"

  enable_dns_hostnames = true
  enable_dns_support = true

  tags = {
    Name = "gj2025-hub-vpc"
  }
}

resource"aws_internet_gateway" "hub" {
  vpc_id = aws_vpc.hub.id

  tags = {
    Name = "gj2025-hub-igw"
  }
}

resource "aws_route_table" "hub_public" {
  vpc_id = aws_vpc.hub.id

  tags = {
    Name = "gj2025-hub-public-rtb"
  }
}
 
resource "aws_route" "hub_public" {
  route_table_id = aws_route_table.hub_public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.hub.id
}

resource "aws_subnet" "hub_public_a" {
  vpc_id = aws_vpc.hub.id
  cidr_block = "10.0.0.0/24"
  availability_zone = "ap-northeast-2a"
  map_public_ip_on_launch = true

  tags = {
    Name = "gj2025-hub-public-subnet-a"
  }
}

resource "aws_subnet" "hub_public_b" {
  vpc_id = aws_vpc.hub.id
  cidr_block = "10.0.1.0/24"
  availability_zone = "ap-northeast-2b"
  map_public_ip_on_launch = true

  tags = {
    Name = "gj2025-hub-public-subnet-b"
  }
}

resource "aws_route_table_association" "hub_public_a" {
  subnet_id = aws_subnet.hub_public_a.id
  route_table_id = aws_route_table.hub_public.id
}

resource "aws_route_table_association" "hub_public_b" {
  subnet_id = aws_subnet.hub_public_b.id
  route_table_id = aws_route_table.hub_public.id
}

resource "aws_route_table" "hub_private_a" {
  vpc_id = aws_vpc.hub.id

  tags = {
    Name = "gj2025-hub-private-rtb-a"
  }
}

resource "aws_route_table" "hub_private_b" {
  vpc_id = aws_vpc.hub.id

  tags = {
    Name = "gj2025-hub-private-rtb-b"
  }
}

resource "aws_subnet" "hub_private_a" {
  vpc_id = aws_vpc.hub.id
  cidr_block = "10.0.2.0/24"
  availability_zone = "ap-northeast-2a"

  tags = {
    Name = "gj2025-hub-private-subnet-a"
  }
}

resource "aws_subnet" "hub_private_b" {
  vpc_id = aws_vpc.hub.id
  cidr_block = "10.0.3.0/24"
  availability_zone = "ap-northeast-2b"

  tags = {
    Name = "gj2025-hub-private-subnet-b"
  }
}

resource "aws_route_table_association" "hub_private_a" {
  subnet_id = aws_subnet.hub_private_a.id
  route_table_id = aws_route_table.hub_private_a.id
}

resource "aws_route_table_association" "hub_private_b" {
  subnet_id = aws_subnet.hub_private_b.id
  route_table_id = aws_route_table.hub_private_b.id
}

resource "aws_eip" "hub_private_a" {
}

resource "aws_nat_gateway" "hub_firewall" {
  depends_on = [aws_internet_gateway.hub]

  allocation_id = aws_eip.hub_private_a.id
  subnet_id = aws_subnet.hub_public_a.id

  tags = {
    Name = "gj2025-hub-ngw"
  }
}


resource "aws_route_table" "hub_firewall" {
  vpc_id = aws_vpc.hub.id

  tags = {
    Name = "gj2025-hub-firewall-rtb"
  }
}

resource "aws_subnet" "hub_firewall" {
  vpc_id = aws_vpc.hub.id
  cidr_block = "10.0.4.0/24"
  availability_zone = "ap-northeast-2a"

  tags = {
    Name = "gj2025-hub-firewall-subnet"
  }
}

resource "aws_route_table_association" "hub_firewall" {
  subnet_id = aws_subnet.hub_firewall.id
  route_table_id = aws_route_table.hub_firewall.id
}

resource "aws_route" "hub_firewall" {
  route_table_id = aws_route_table.hub_firewall.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id = aws_nat_gateway.hub_firewall.id
}
