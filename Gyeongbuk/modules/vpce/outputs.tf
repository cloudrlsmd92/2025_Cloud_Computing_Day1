output "vpce_eni_ids" {
  value = aws_vpc_endpoint.hub_to_app.network_interface_ids
}