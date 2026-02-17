terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Backend configured at init time (CLI) to your S3+DynamoDB
  backend "s3" {}
}
