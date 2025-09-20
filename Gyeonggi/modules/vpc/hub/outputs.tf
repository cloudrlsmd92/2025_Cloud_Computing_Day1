output "hub_vpc_id" {
    value = aws_vpc.hub.id
}

output "hub_vpc_cidr" {
    value = aws_vpc.hub.cidr_block
}

output "hub_public_a_id" {
    value = aws_subnet.hub_public_a.id
}

output "hub_public_c_id" {
    value = aws_subnet.hub_public_c.id
}

output "hub_public_rt_id" {
    value = aws_route_table.hub_public.id
}