resource "aws_vpc" "hub" {
  cidr_block = "10.0.0.0/16"

  enable_dns_hostnames = true
  enable_dns_support = true

  tags = {
    Name = "skills-hub-vpc"
  }
}

resource"aws_internet_gateway" "hub" {
  vpc_id = aws_vpc.hub.id

  tags = {
    Name = "skills-hub-igw"
  }
}

resource "aws_route_table" "hub_public" {
  vpc_id = aws_vpc.hub.id

  tags = {
    Name = "skills-hub-public-rtb"
  }
}

resource "aws_route_table" "hub_igw" {
  vpc_id = aws_vpc.hub.id

  tags = {
    Name = "skills-hub-igw-rtb"
  }
}

resource "aws_subnet" "hub_public_a" {
  vpc_id = aws_vpc.hub.id
  cidr_block = "10.0.0.0/24"
  availability_zone = "ap-northeast-2a"
  map_public_ip_on_launch = true

  tags = {
    Name = "skills-hub-subnet-a"
  }
}

resource "aws_subnet" "hub_public_b" {
  vpc_id = aws_vpc.hub.id
  cidr_block = "10.0.1.0/24"
  availability_zone = "ap-northeast-2b"
  map_public_ip_on_launch = true

  tags = {
    Name = "skills-hub-subnet-b"
  }
}

resource "aws_route_table_association" "hub_igw" {
  gateway_id     = aws_internet_gateway.hub.id
  route_table_id = aws_route_table.hub_igw.id
}

resource "aws_route_table_association" "hub_public_a" {
  subnet_id = aws_subnet.hub_public_a.id
  route_table_id = aws_route_table.hub_public.id
}

resource "aws_route_table_association" "hub_public_b" {
  subnet_id = aws_subnet.hub_public_b.id
  route_table_id = aws_route_table.hub_public.id
}

resource "aws_route_table" "hub_inspect" {
  vpc_id = aws_vpc.hub.id

  tags = {
    Name = "skills-inspect-rtb"
  }
}

resource "aws_subnet" "hub_inspect_a" {
  vpc_id = aws_vpc.hub.id
  cidr_block = "10.0.2.0/24"
  availability_zone = "ap-northeast-2a"

  tags = {
    Name = "skills-inspect-subnet-a"
  }
}

resource "aws_subnet" "hub_inspect_b" {
  vpc_id = aws_vpc.hub.id
  cidr_block = "10.0.3.0/24"
  availability_zone = "ap-northeast-2b"

  tags = {
    Name = "skills-inspect-subnet-b"
  }
}

resource "aws_route_table_association" "hub_firewall_a" {
  subnet_id = aws_subnet.hub_inspect_a.id
  route_table_id = aws_route_table.hub_inspect.id
}

resource "aws_route_table_association" "hub_firewall_b" {
  subnet_id = aws_subnet.hub_inspect_b.id
  route_table_id = aws_route_table.hub_inspect.id
}

resource "aws_route" "hub_inspect" {
  route_table_id = aws_route_table.hub_inspect.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.hub.id
}
