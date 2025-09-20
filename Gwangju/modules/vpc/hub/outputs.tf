output "hub_vpc_id" {
  value = aws_vpc.hub.id
}

output "hub_public_a_id" {
  value = aws_subnet.hub_public_a.id
}

output "hub_public_b_id" {
  value = aws_subnet.hub_public_b.id
}

output "hub_private_a_id" {
  value = aws_subnet.hub_private_a.id
}

output "hub_private_b_id" {
  value = aws_subnet.hub_private_b.id
}

output "hub_firewall_id" {
  value = aws_subnet.hub_firewall.id
}

output "hub_public_rt_id" {
  value = aws_route_table.hub_public.id
}

output "hub_private_a_rt_id" {
  value = aws_route_table.hub_private_a.id
}

output "hub_private_b_rt_id" {
  value = aws_route_table.hub_private_b.id
}

output "hub_firewall_rt_id" {
  value = aws_route_table.hub_firewall.id
}