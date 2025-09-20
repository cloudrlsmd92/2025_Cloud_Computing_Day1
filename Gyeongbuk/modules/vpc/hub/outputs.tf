output "hub_vpc_cidr" {
  value = aws_vpc.hub.cidr_block
}

output "hub_vpc_id" {
  value = aws_vpc.hub.id
}

output "hub_public_a_id" {
  value = aws_subnet.hub_public_a.id
}

output "hub_public_b_id" {
  value = aws_subnet.hub_public_b.id
}

output "hub_inspect_a_id" {
  value = aws_subnet.hub_inspect_a.id
}

output "hub_inspect_b_id" {
  value = aws_subnet.hub_inspect_b.id
}

output "hub_public_rt_id" {
  value = aws_route_table.hub_public.id
}

output "hub_igw_rt_id" {
  value = aws_route_table.hub_igw.id
}

output "hub_inspect_rt_id" {
  value = aws_route_table.hub_inspect.id
}

output "hub_public_a_az" {
  value = aws_subnet.hub_public_a.availability_zone
}

output "hub_public_b_az" {
  value = aws_subnet.hub_public_b.availability_zone
}