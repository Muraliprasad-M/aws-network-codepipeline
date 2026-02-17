locals {
  codebuild_env = [
    { name = "AWS_DEFAULT_REGION", value = var.region,            type = "PLAINTEXT" },
    { name = "TF_BACKEND_BUCKET",  value = var.tf_backend_bucket, type = "PLAINTEXT" },
    { name = "TF_BACKEND_KEY",     value = var.tf_backend_key,    type = "PLAINTEXT" },
    { name = "TF_BACKEND_REGION",  value = var.tf_backend_region, type = "PLAINTEXT" },
    { name = "TF_BACKEND_DDB",     value = var.tf_backend_ddb,    type = "PLAINTEXT" },
  ]
}

resource "aws_codebuild_project" "tf_plan" {
  name         = "${var.project_name}-tf-plan"
  description  = "Terraform plan"
  service_role = aws_iam_role.codebuild_role.arn

  artifacts { type = "CODEPIPELINE" }
  source     { type = "CODEPIPELINE" buildspec = file("${path.module}/buildspec-plan.yml") }

  environment {
    compute_type                = "BUILD_GENERAL1_MEDIUM"
    image                       = "aws/codebuild/standard:7.0"
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"

    dynamic "environment_variable" {
      for_each = local.codebuild_env
      content {
        name  = environment_variable.value.name
        value = environment_variable.value.value
        type  = environment_variable.value.type
      }
    }
  }
  logs_config { cloudwatch_logs { status = "ENABLED" } }
  tags = local.common_tags
}

resource "aws_codebuild_project" "tf_apply" {
  name         = "${var.project_name}-tf-apply"
  description  = "Terraform apply"
  service_role = aws_iam_role.codebuild_role.arn

  artifacts { type = "CODEPIPELINE" }
  source     { type = "CODEPIPELINE" buildspec = file("${path.module}/buildspec-apply.yml") }

  environment {
    compute_type                = "BUILD_GENERAL1_MEDIUM"
    image                       = "aws/codebuild/standard:7.0"
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"

    dynamic "environment_variable" {
      for_each = local.codebuild_env
      content {
        name  = environment_variable.value.name
        value = environment_variable.value.value
        type  = environment_variable.value.type
      }
    }
  }
  logs_config { cloudwatch_logs { status = "ENABLED" } }
  tags = local.common_tags
}
