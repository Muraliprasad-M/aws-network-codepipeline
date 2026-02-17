resource "aws_networkfirewall_rule_group" "stateful_allow_all" {
  count    = var.create_network_firewall ? 1 : 0
  capacity = 100
  name     = "${var.project_name}-nfw-stateful-allow-all"
  type     = "STATEFUL"

  rule_group {
    rules_source {
      rules_string = "pass tls any any -> any any (msg:"allow all"; sid:1;)"
    }
  }

  tags = merge(local.common_tags, { Name = "${var.project_name}-nfw-stateful-allow-all" })
}

resource "aws_networkfirewall_firewall_policy" "this" {
  count = var.create_network_firewall ? 1 : 0
  name  = "${var.project_name}-nfw-policy"

  firewall_policy {
    stateless_default_actions          = ["aws:forward_to_sfe"]
    stateless_fragment_default_actions = ["aws:forward_to_sfe"]
    stateful_default_actions           = ["aws:alert_strict", "aws:drop_strict"]

    stateful_rule_group_reference {
      resource_arn = aws_networkfirewall_rule_group.stateful_allow_all[0].arn
    }
  }

  tags = merge(local.common_tags, { Name = "${var.project_name}-nfw-policy" })
}

resource "aws_networkfirewall_firewall" "this" {
  count               = var.create_network_firewall ? 1 : 0
  name                = "${var.project_name}-nfw"
  firewall_policy_arn = aws_networkfirewall_firewall_policy.this[0].arn
  vpc_id              = aws_vpc.this.id

  # One firewall subnet per AZ
  subnet_mapping { subnet_id = aws_subnet.firewall["eu-west-2a"].id }
  subnet_mapping { subnet_id = aws_subnet.firewall["eu-west-2b"].id }
  subnet_mapping { subnet_id = aws_subnet.firewall["eu-west-2c"].id }

  delete_protection                 = false
  subnet_change_protection          = false
  firewall_policy_change_protection = false

  tags = merge(local.common_tags, { Name = "${var.project_name}-nfw" })
}
