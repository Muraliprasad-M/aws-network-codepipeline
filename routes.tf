# Public RTs -> IGW
resource "aws_route_table" "public" {
  for_each = aws_subnet.public
  vpc_id   = aws_vpc.this.id
  tags     = merge(local.common_tags, { Name = "${var.project_name}-rt-public-${each.key}", Tier = "public" })
}

resource "aws_route" "public_default" {
  for_each               = aws_route_table.public
  route_table_id         = each.value.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

resource "aws_route_table_association" "public_assoc" {
  for_each       = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public[each.key].id
}

# Private RTs: RFC1918 to TGW (east-west). 0.0.0.0/0 via NFW endpoint is added in egress.tf
resource "aws_route_table" "private" {
  for_each = aws_subnet.private
  vpc_id   = aws_vpc.this.id
  tags     = merge(local.common_tags, { Name = "${var.project_name}-rt-private-${each.key}", Tier = "private" })
}

resource "aws_route" "private_to_tgw_10" {
  for_each               = aws_route_table.private
  route_table_id         = each.value.id
  destination_cidr_block = "10.0.0.0/8"
  transit_gateway_id     = aws_ec2_transit_gateway.this.id
}
resource "aws_route" "private_to_tgw_172" {
  for_each               = aws_route_table.private
  route_table_id         = each.value.id
  destination_cidr_block = "172.16.0.0/12"
  transit_gateway_id     = aws_ec2_transit_gateway.this.id
}
resource "aws_route" "private_to_tgw_192" {
  for_each               = aws_route_table.private
  route_table_id         = each.value.id
  destination_cidr_block = "192.168.0.0/16"
  transit_gateway_id     = aws_ec2_transit_gateway.this.id
}

resource "aws_route_table_association" "private_assoc" {
  for_each       = aws_subnet.private
  subnet_id      = each.value.id
  route_table_id = aws_route_table.private[each.key].id
}
