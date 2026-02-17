# CodePipeline role
data "aws_iam_policy_document" "codepipeline_assume" {
  statement {
    effect = "Allow"
    principals { type = "Service" identifiers = ["codepipeline.amazonaws.com"] }
    actions = ["sts:AssumeRole"]
  }
}
resource "aws_iam_role" "codepipeline_role" {
  name               = "${var.project_name}-codepipeline-role"
  assume_role_policy = data.aws_iam_policy_document.codepipeline_assume.json
  tags               = local.common_tags
}

data "aws_iam_policy_document" "codepipeline_policy" {
  statement {
    sid     = "S3Artifacts"
    effect  = "Allow"
    actions = ["s3:*"]
    resources = [aws_s3_bucket.artifacts.arn, "${aws_s3_bucket.artifacts.arn}/*"]
  }
  statement {
    sid     = "CodeBuild"
    effect  = "Allow"
    actions = ["codebuild:BatchGetBuilds","codebuild:StartBuild"]
    resources = ["*"]
  }
  statement {
    sid     = "UseConnection"
    effect  = "Allow"
    actions = ["codeconnections:UseConnection"]
    resources = [ var.create_github_connection ? aws_codestarconnections_connection.github[0].arn : var.github_connection_arn ]
  }
  statement {
    sid     = "PassRoleToCodeBuild"
    effect  = "Allow"
    actions = ["iam:PassRole"]
    resources = [ aws_iam_role.codebuild_role.arn ]
    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = ["codebuild.amazonaws.com"]
    }
  }
}
resource "aws_iam_policy" "codepipeline_policy" {
  name   = "${var.project_name}-codepipeline-policy"
  policy = data.aws_iam_policy_document.codepipeline_policy.json
}
resource "aws_iam_role_policy_attachment" "codepipeline_attach" {
  role       = aws_iam_role.codepipeline_role.name
  policy_arn = aws_iam_policy.codepipeline_policy.arn
}

# CodeBuild role (executes Terraform)
data "aws_iam_policy_document" "codebuild_assume" {
  statement {
    effect = "Allow"
    principals { type = "Service" identifiers = ["codebuild.amazonaws.com"] }
    actions = ["sts:AssumeRole"]
  }
}
resource "aws_iam_role" "codebuild_role" {
  name               = "${var.project_name}-codebuild-role"
  assume_role_policy = data.aws_iam_policy_document.codebuild_assume.json
  tags               = local.common_tags
}

# Broad permissions for bring-up — narrow later
data "aws_iam_policy_document" "codebuild_policy" {
  # Logs
  statement { effect="Allow" actions=["logs:CreateLogGroup","logs:CreateLogStream","logs:PutLogEvents"] resources=["*"] }
  # S3 artifacts & TF backend
  statement { effect="Allow" actions=["s3:*"] resources=["*"] }
  # State lock
  statement { effect="Allow" actions=["dynamodb:*"] resources=["*"] }
  # Resources managed by TF here
  statement { effect="Allow" actions=["ec2:*","network-firewall:*","iam:GetRole","iam:PassRole","kms:*"] resources=["*"] }
}
resource "aws_iam_policy" "codebuild_policy" {
  name   = "${var.project_name}-codebuild-policy"
  policy = data.aws_iam_policy_document.codebuild_policy.json
}
resource "aws_iam_role_policy_attachment" "codebuild_attach" {
  role       = aws_iam_role.codebuild_role.name
  policy_arn = aws_iam_policy.codebuild_policy.arn
}
