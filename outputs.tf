output "vpc_id"                { value = aws_vpc.this.id }
output "public_subnet_ids"     { value = [for s in aws_subnet.public  : s.id] }
output "private_subnet_ids"    { value = [for s in aws_subnet.private : s.id] }
output "firewall_subnet_ids"   { value = [for s in aws_subnet.firewall: s.id] }
output "tgw_id"                { value = aws_ec2_transit_gateway.this.id }
output "tgw_rt_id"             { value = aws_ec2_transit_gateway_route_table.this.id }
output "tgw_vpc_attachment_id" { value = aws_ec2_transit_gateway_vpc_attachment.this.id }
output "network_firewall_name" { value = try(aws_networkfirewall_firewall.this[0].name, null) }
