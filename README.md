# AWS Network + CodePipeline (Terraform)

This repo provisions a VPC (10.232.0.0/22) across 3 AZs with:
- Public (egress) subnets per AZ: 10.232.0.0/26, 10.232.0.64/26, 10.232.0.128/26
- Private subnets per AZ: 10.232.1.0/24, 10.232.2.0/24, 10.232.3.0/24
- AWS Network Firewall subnets per AZ: 10.232.0.192/28, 10.232.0.208/28, 10.232.0.224/28
- NAT per AZ and routing: Private -> NFW endpoint -> NAT -> IGW
- TGW with VPC attachment (private subnets) and route table assoc/propagation
- CodePipeline + CodeBuild pipeline connected to GitHub via CodeConnections

## One-time prerequisites
1. Create Terraform state backend:
   - S3 bucket (e.g., `my-tfstate-bucket`)
   - DynamoDB table (e.g., `my-tf-locks`, PK `LockID`)
2. Create and **Authorize** an AWS CodeConnections GitHub connection (or let TF create a PENDING connection and then authorize in console).

## Bootstrap
```bash
terraform init           -backend-config="bucket=my-tfstate-bucket"           -backend-config="key=network/terraform.tfstate"           -backend-config="region=eu-west-2"           -backend-config="dynamodb_table=my-tf-locks"

# Using an existing authorized connection ARN
terraform apply           -var="github_owner=<your-gh-owner>"           -var="github_repo=<your-public-repo>"           -var="github_branch=main"           -var="create_github_connection=false"           -var="github_connection_arn=arn:aws:codestar-connections:eu-west-2:<acct-id>:connection/<id>"           -var="tf_backend_bucket=my-tfstate-bucket"           -var="tf_backend_key=network/terraform.tfstate"           -var="tf_backend_region=eu-west-2"           -var="tf_backend_ddb=my-tf-locks"
```

After the pipeline is created and the connection is authorized, push changes to the repo. The pipeline will run: Source -> Plan -> Manual Approval -> Apply.
