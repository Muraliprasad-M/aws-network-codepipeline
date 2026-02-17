resource "aws_ec2_transit_gateway" "this" {
  description     = "${var.project_name}-tgw"
  amazon_side_asn = 64512
  tags            = merge(local.common_tags, { Name = "${var.project_name}-tgw" })
}

resource "aws_ec2_transit_gateway_route_table" "this" {
  transit_gateway_id = aws_ec2_transit_gateway.this.id
  tags               = merge(local.common_tags, { Name = "${var.project_name}-tgw-rt" })
}

resource "aws_ec2_transit_gateway_vpc_attachment" "this" {
  transit_gateway_id = aws_ec2_transit_gateway.this.id
  vpc_id             = aws_vpc.this.id
  subnet_ids         = [for s in aws_subnet.private : s.value.id]  # attach all private subnets
  dns_support        = "enable"
  ipv6_support       = "disable"
  tags               = merge(local.common_tags, { Name = "${var.project_name}-tgw-attach" })
}

resource "aws_ec2_transit_gateway_route_table_association" "assoc" {
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.this.id
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.this.id
}

resource "aws_ec2_transit_gateway_route_table_propagation" "prop" {
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.this.id
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.this.id
}
