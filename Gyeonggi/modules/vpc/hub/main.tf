resource "aws_vpc" "hub" {
  cidr_block = "172.28.0.0/16"

  enable_dns_hostnames = true
  enable_dns_support = true

  tags = {
    Name = "ws25-hub-vpc"
  }
}

resource"aws_internet_gateway" "hub" {
  vpc_id = aws_vpc.hub.id

  tags = {
    Name = "ws25-hub-igw"
  }
}

resource "aws_route_table" "hub_public" {
  vpc_id = aws_vpc.hub.id

  tags = {
    Name = "ws25-hub-pub-rt"
  }
}
 
resource "aws_route" "hub_public" {
  route_table_id = aws_route_table.hub_public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.hub.id
}

resource "aws_subnet" "hub_public_a" {
  vpc_id = aws_vpc.hub.id
  cidr_block = "172.28.0.0/20"
  availability_zone = "ap-northeast-2a"
  map_public_ip_on_launch = true

  tags = {
    Name = "ws25-hub-pub-a"
  }
}

resource "aws_subnet" "hub_public_c" {
  vpc_id = aws_vpc.hub.id
  cidr_block = "172.28.16.0/20"
  availability_zone = "ap-northeast-2c"
  map_public_ip_on_launch = true

  tags = {
    Name = "ws25-hub-pub-c"
  }
}

resource "aws_route_table_association" "hub_public_a" {
  subnet_id = aws_subnet.hub_public_a.id
  route_table_id = aws_route_table.hub_public.id
}

resource "aws_route_table_association" "hub_public_c" {
  subnet_id = aws_subnet.hub_public_c.id
  route_table_id = aws_route_table.hub_public.id
}