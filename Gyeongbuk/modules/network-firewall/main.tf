resource "aws_networkfirewall_firewall" "firewall" {
  name                = "skills-firewall"
  firewall_policy_arn = aws_networkfirewall_firewall_policy.firewall.arn
  vpc_id              = var.hub_vpc_id

  subnet_mapping {
    subnet_id = var.hub_inspect_a_id
  }

  subnet_mapping {
    subnet_id = var.hub_inspect_b_id
  }

  tags = {
    Name = "skills-firewall"
  }
}

resource "aws_networkfirewall_rule_group" "firewall" {
  capacity = 10
  name     = "skills-firewall-rule"
  type     = "STATEFUL"
  rules    = file("${path.module}/../../src/network-firewall/suricata.rules")
  tags = {
    Name = "skills-firewall-rule"
  }
}

resource "aws_networkfirewall_firewall_policy" "firewall" {
  name = "skills-firewall-policy"

  firewall_policy {
    stateless_default_actions          = ["aws:forward_to_sfe"]
    stateless_fragment_default_actions = ["aws:forward_to_sfe"]
    stateful_rule_group_reference {
      resource_arn = aws_networkfirewall_rule_group.firewall.arn
    }
  }

  tags = {
    Name = "skills-firewall-policy"
  }
}

resource "aws_route" "hub_public" {
  route_table_id         = var.hub_public_rt_id
  destination_cidr_block = "0.0.0.0/0"

  vpc_endpoint_id        = element([for ss in tolist(aws_networkfirewall_firewall.firewall.firewall_status[0].sync_states) : ss.attachment[0].endpoint_id if ss.availability_zone == var.hub_public_a_az], 0)
}

resource "aws_route" "hub_igw_a" {
  route_table_id         = var.hub_igw_rt_id
  destination_cidr_block = "10.0.0.0/24"

  vpc_endpoint_id        = element([for ss in tolist(aws_networkfirewall_firewall.firewall.firewall_status[0].sync_states) : ss.attachment[0].endpoint_id if ss.availability_zone == var.hub_public_a_az], 0)
}

resource "aws_route" "hub_igw_b" {
  route_table_id         = var.hub_igw_rt_id
  destination_cidr_block = "10.0.1.0/24"

  vpc_endpoint_id        = element([for ss in tolist(aws_networkfirewall_firewall.firewall.firewall_status[0].sync_states) : ss.attachment[0].endpoint_id if ss.availability_zone == var.hub_public_b_az], 0)
}
