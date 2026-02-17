# EIP and NAT Gateway per AZ (in public subnets)
resource "aws_eip" "nat" {
  for_each = aws_subnet.public
  domain   = "vpc"
  tags     = merge(local.common_tags, { Name = "${var.project_name}-eip-nat-${each.key}" })
}

resource "aws_nat_gateway" "this" {
  for_each      = aws_subnet.public
  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = each.value.id
  tags          = merge(local.common_tags, { Name = "${var.project_name}-nat-${each.key}" })
  depends_on    = [aws_internet_gateway.igw]
}

# Firewall subnet RTs -> default to NAT (same AZ)
resource "aws_route_table" "firewall" {
  for_each = aws_subnet.firewall
  vpc_id   = aws_vpc.this.id
  tags     = merge(local.common_tags, { Name = "${var.project_name}-rt-firewall-${each.key}", Tier = "firewall" })
}

resource "aws_route" "firewall_default_to_nat" {
  for_each               = aws_route_table.firewall
  route_table_id         = each.value.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this[each.key].id
}

resource "aws_route_table_association" "firewall_assoc" {
  for_each       = aws_subnet.firewall
  subnet_id      = each.value.id
  route_table_id = aws_route_table.firewall[each.key].id
}

# ---- NFW endpoint discovery & private default routes to endpoints ----
locals {
  nfw_sync_states = var.create_network_firewall ? try(aws_networkfirewall_firewall.this[0].firewall_status[0].sync_states, []) : []
  nfw_attachments = var.create_network_firewall ? flatten([
    for ss in local.nfw_sync_states : [
      for att in ss.attachment : {
        subnet_id   = att.subnet_id
        endpoint_id = att.endpoint_id
      }
    ]
  ]) : []

  # Map firewall subnet id -> AZ name (key matches aws_subnet.firewall keys)
  fw_subnet_az_by_id = { for az, s in aws_subnet.firewall : s.id => az }

  # AZ name -> endpoint_id
  nfw_endpoint_by_az = var.create_network_firewall ? {
    for a in local.nfw_attachments :
    local.fw_subnet_az_by_id[a.subnet_id] => a.endpoint_id
  } : {}
}

# Add 0.0.0.0/0 on PRIVATE RTs to the NFW endpoint in the SAME AZ
resource "aws_route" "private_default_to_nfw" {
  for_each               = var.create_network_firewall ? aws_route_table.private : {}
  route_table_id         = each.value.id
  destination_cidr_block = "0.0.0.0/0"
  vpc_endpoint_id        = local.nfw_endpoint_by_az[each.key]
}
