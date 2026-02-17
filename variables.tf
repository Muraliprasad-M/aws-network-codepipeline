variable "project_name" { type = string  default = "net-foundation" }
variable "region"       { type = string  default = "eu-west-2" }

# VPC as requested
variable "vpc_cidr"     { type = string  default = "10.232.0.0/22" }

# AZs to use (ordered a/b/c)
variable "azs" {
  description = "AZs used for this VPC, ordered a/b/c"
  type        = list(string)
  default     = ["eu-west-2a", "eu-west-2b", "eu-west-2c"]
}

# --- Explicit CIDRs per AZ (Option A) ---

# Public egress subnets (IGW side, also host NAT per AZ)
variable "public_subnet_cidrs" {
  description = "AZ -> CIDR for public (egress) subnets"
  type        = map(string)
  default = {
    "eu-west-2a" = "10.232.0.0/26"
    "eu-west-2b" = "10.232.0.64/26"
    "eu-west-2c" = "10.232.0.128/26"
  }
}

# Private application subnets
variable "private_subnet_cidrs" {
  description = "AZ -> CIDR for private subnets"
  type        = map(string)
  default = {
    "eu-west-2a" = "10.232.1.0/24"
    "eu-west-2b" = "10.232.2.0/24"
    "eu-west-2c" = "10.232.3.0/24"
  }
}

# AWS Network Firewall endpoint subnets
variable "firewall_subnet_cidrs" {
  description = "AZ -> CIDR for Network Firewall endpoint subnets"
  type        = map(string)
  default = {
    "eu-west-2a" = "10.232.0.192/28"
    "eu-west-2b" = "10.232.0.208/28"
    "eu-west-2c" = "10.232.0.224/28"
  }
}

variable "tags" {
  type = map(string)
  default = { Owner = "Infra", Purpose = "Network-Base" }
}

variable "create_network_firewall" { type = bool default = true }

# ---------- Pipeline inputs ----------
variable "github_owner"  { type = string }
variable "github_repo"   { type = string }
variable "github_branch" { type = string default = "main" }

# Create a new CodeConnections GitHub connection (then authorize in console), or pass an existing ARN
variable "create_github_connection" { type = bool   default = true }
variable "github_connection_arn"    { type = string default = "" }

# Terraform backend (passed to CodeBuild at runtime)
variable "tf_backend_bucket" { type = string }
variable "tf_backend_key"    { type = string }
variable "tf_backend_region" { type = string }
variable "tf_backend_ddb"    { type = string }
