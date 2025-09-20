resource "aws_vpc_peering_connection" "hub_app" {
  peer_owner_id = data.aws_caller_identity.caller.account_id
  peer_vpc_id   = var.hub_vpc_id
  vpc_id        = var.app_vpc_id

  auto_accept = true

  tags = {
    Name = "ws25-peering"
  }
}

# Hub
resource "aws_route" "hut_to_app_public" {
  route_table_id            = var.hub_public_rt_id
  destination_cidr_block    = var.app_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.hub_app.id
}

# App
resource "aws_route" "app_to_hub_public" {
  route_table_id            = var.app_public_rt_id
  destination_cidr_block    = var.hub_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.hub_app.id
}

resource "aws_route" "app_to_hub_private_a" {
  route_table_id            = var.app_private_a_rt_id
  destination_cidr_block    = var.hub_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.hub_app.id
}

resource "aws_route" "app_to_hub_private_b" {
  route_table_id            = var.app_private_b_rt_id
  destination_cidr_block    = var.hub_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.hub_app.id
}

resource "aws_route" "app_to_hub_private_c" {
  route_table_id            = var.app_private_c_rt_id
  destination_cidr_block    = var.hub_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.hub_app.id
}

resource "aws_route" "app_to_hub_protected_a" {
  route_table_id            = var.app_protected_a_rt_id
  destination_cidr_block    = var.hub_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.hub_app.id
}

resource "aws_route" "app_to_hub_protected_c" {
  route_table_id            = var.app_protected_c_rt_id
  destination_cidr_block    = var.hub_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.hub_app.id
}