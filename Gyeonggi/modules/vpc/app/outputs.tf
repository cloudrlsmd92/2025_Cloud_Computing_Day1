output "app_vpc_id" {
    value = aws_vpc.app.id
}

output "app_vpc_cidr" {
    value = aws_vpc.app.cidr_block
}

output "app_public_a_id" {
    value = aws_subnet.app_public_a.id
}

output "app_public_b_id" {
    value = aws_subnet.app_public_b.id
}

output "app_public_c_id" {
    value = aws_subnet.app_public_c.id
}

output "app_private_a_id" {
    value = aws_subnet.app_private_a.id
}

output "app_private_b_id" {
    value = aws_subnet.app_private_b.id
}

output "app_private_c_id" {
    value = aws_subnet.app_private_c.id
}

output "app_protected_a_id" {
    value = aws_subnet.app_protected_a.id
}

output "app_protected_c_id" {
    value = aws_subnet.app_protected_c.id
}

output "app_public_rt_id" {
    value = aws_route_table.app_public.id
}

output "app_private_a_rt_id" {
    value = aws_route_table.app_private_a.id
}

output "app_private_b_rt_id" {
    value = aws_route_table.app_private_b.id
}

output "app_private_c_rt_id" {
    value = aws_route_table.app_private_c.id
}

output "app_protected_a_rt_id" {
    value = aws_route_table.app_protected_a.id
}

output "app_protected_c_rt_id" {
    value = aws_route_table.app_protected_c.id
}