resource "aws_networkfirewall_firewall" "firewall" {
  name                = "gj2025-firewall"
  firewall_policy_arn = aws_networkfirewall_firewall_policy.firewall.arn
  vpc_id              = var.hub_vpc_id

  subnet_mapping {
    subnet_id = var.hub_firewall_id
  }

  tags = {
    Name = "gj2025-firewall"
  }
}

resource "aws_networkfirewall_logging_configuration" "firewall" {
  firewall_arn = aws_networkfirewall_firewall.firewall.arn

  logging_configuration {
    log_destination_config {
      log_destination_type = "CloudWatchLogs"
      log_type             = "FLOW"
      log_destination = {
        logGroup = var.firewall_log_group_name
      }
    }
  }
}

resource "aws_networkfirewall_rule_group" "firewall" {
  capacity = 10
  name     = "gj2025-firewall-rule"
  type     = "STATEFUL"
  rules    = file("${path.module}/../../src/network-firewall/suricata.rules")
  tags = {
    Name = "gj2025-firewall-rule"
  }
}

resource "aws_networkfirewall_firewall_policy" "firewall" {
  name = "gj2025-firewall-policy"

  firewall_policy {
    stateless_default_actions          = ["aws:forward_to_sfe"]
    stateless_fragment_default_actions = ["aws:forward_to_sfe"]
    stateful_rule_group_reference {
      resource_arn = aws_networkfirewall_rule_group.firewall.arn
    }
  }

  tags = {
    Name = "gj2025-firewall-policy"
  }
}

resource "aws_route" "hub_public" {
  route_table_id         = var.hub_public_rt_id
  destination_cidr_block = "192.168.0.0/16"

  vpc_endpoint_id = one([
    for state in aws_networkfirewall_firewall.firewall.firewall_status[0].sync_states :
    one([
      for a in state.attachment :
      a.endpoint_id
    ])
  ])
}

resource "aws_route" "hub_private_a" {
  route_table_id         = var.hub_private_a_rt_id
  destination_cidr_block = "0.0.0.0/0"

  vpc_endpoint_id = one([
    for state in aws_networkfirewall_firewall.firewall.firewall_status[0].sync_states :
    one([
      for a in state.attachment :
      a.endpoint_id
    ])
  ])
}

resource "aws_route" "hub_private_b" {
  route_table_id         = var.hub_private_b_rt_id
  destination_cidr_block = "0.0.0.0/0"

  vpc_endpoint_id = one([
    for state in aws_networkfirewall_firewall.firewall.firewall_status[0].sync_states :
    one([
      for a in state.attachment :
      a.endpoint_id
    ])
  ])
}
