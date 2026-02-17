locals {
  azs = var.azs

  # Validate maps align with AZs
  validate_public  = length(setsubtract(keys(var.public_subnet_cidrs),  toset(local.azs))) == 0
  validate_private = length(setsubtract(keys(var.private_subnet_cidrs), toset(local.azs))) == 0
  validate_fw      = length(setsubtract(keys(var.firewall_subnet_cidrs),toset(local.azs))) == 0

  rfc1918_cidrs = ["10.0.0.0/8","172.16.0.0/12","192.168.0.0/16"]

  common_tags = merge(var.tags, { Project = var.project_name })
}
