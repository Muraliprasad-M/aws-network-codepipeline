resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = merge(local.common_tags, { Name = "${var.project_name}-vpc" })
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.this.id
  tags   = merge(local.common_tags, { Name = "${var.project_name}-igw" })
}

# Public egress subnets (map to IGW RT, host NAT per AZ)
resource "aws_subnet" "public" {
  for_each                = var.public_subnet_cidrs
  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value
  availability_zone       = each.key
  map_public_ip_on_launch = true
  tags = merge(local.common_tags, { Name = "${var.project_name}-public-${each.key}", Tier = "public" })
}

# Private application subnets
resource "aws_subnet" "private" {
  for_each = var.private_subnet_cidrs
  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value
  availability_zone = each.key
  tags = merge(local.common_tags, { Name = "${var.project_name}-private-${each.key}", Tier = "private" })
}

# Network Firewall endpoint subnets (one per AZ)
resource "aws_subnet" "firewall" {
  for_each = var.firewall_subnet_cidrs
  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value
  availability_zone = each.key
  tags = merge(local.common_tags, { Name = "${var.project_name}-firewall-${each.key}", Tier = "firewall" })
}
