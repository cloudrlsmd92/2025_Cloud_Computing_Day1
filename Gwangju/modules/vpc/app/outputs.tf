output "app_vpc_id" {
    value = aws_vpc.app.id
}

output "app_private_a_id" {
    value = aws_subnet.app_private_a.id
}

output "app_private_b_id" {
    value = aws_subnet.app_private_b.id
}

output "app_protected_a_id" {
    value = aws_subnet.app_protected_a.id
}

output "app_protected_b_id" {
    value = aws_subnet.app_protected_b.id
}

output "app_private_a_rt_id" {
    value = aws_route_table.app_private_a.id
}

output "app_private_b_rt_id" {
    value = aws_route_table.app_private_b.id
}

output "app_protected_a_rt_id" {
    value = aws_route_table.app_protected_a.id
}

output "app_protected_b_rt_id" {
    value = aws_route_table.app_protected_b.id
}