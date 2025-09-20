resource "aws_cloudwatch_log_group" "firewall" {
  name = "/gj2025/firewall"

  tags = {
    Name = "/gj2025/firewall"
  }
}