data "aws_iam_policy_document" "codepipeline_assume" {
  statement {
    sid     = "CodePipelineAssume"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["codepipeline.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "codebuild_assume" {
  statement {
    sid     = "CodeBuildAssume"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["codebuild.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "codepipeline" {
  statement {
    sid = "ArtifactBucket"
    actions = [
      "s3:GetObject",
      "s3:GetObjectVersion",
      "s3:PutObject",
      "s3:GetBucketVersioning",
      "s3:ListBucket",
    ]
    resources = [
      module.state_bucket.arn,
      "${module.state_bucket.arn}/*",
    ]
  }

  statement {
    sid       = "PassBuildRoles"
    actions   = ["iam:PassRole"]
    resources = [aws_iam_role.codepipeline.arn, aws_iam_role.codebuild.arn]
  }

  statement {
    sid = "CodeCommitSource"
    actions = [
      "codecommit:GetBranch",
      "codecommit:GetCommit",
      "codecommit:UploadArchive",
      "codecommit:GetUploadArchiveStatus",
      "codecommit:CancelUploadArchive",
    ]
    resources = ["*"]
  }

  statement {
    sid = "StartCodeBuild"
    actions = [
      "codebuild:StartBuild",
      "codebuild:BatchGetBuilds",
      "codebuild:StopBuild",
    ]
    resources = ["*"]
  }
}

data "aws_iam_policy_document" "codebuild" {
  statement {
    sid = "Logs"
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]
    resources = ["*"]
  }

  statement {
    sid = "ArtifactAndStateBucket"
    actions = [
      "s3:GetObject",
      "s3:GetObjectVersion",
      "s3:PutObject",
      "s3:ListBucket",
    ]
    resources = [
      module.state_bucket.arn,
      "${module.state_bucket.arn}/*",
    ]
  }

  statement {
    sid = "CodeCommitPull"
    actions = [
      "codecommit:GitPull",
      "codecommit:Get*",
      "codecommit:List*",
    ]
    resources = ["*"]
  }

  statement {
    sid = "TerraformApply"
    actions = [
      "ec2:*",
      "iam:*",
      "kms:*",
      "lambda:*",
      "rds:*",
      "secretsmanager:*",
      "ssm:*",
      "dlm:*",
      "events:*",
      "codecommit:*",
      "codebuild:*",
      "codepipeline:*",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role" "codepipeline" {
  name               = "CodePipeline_Role"
  description        = "CodePipeline service role"
  assume_role_policy = data.aws_iam_policy_document.codepipeline_assume.json
  tags               = var.tags
}

resource "aws_iam_role_policy" "codepipeline" {
  name   = "codepipeline_execute_policy"
  role   = aws_iam_role.codepipeline.id
  policy = data.aws_iam_policy_document.codepipeline.json
}

resource "aws_iam_role" "codebuild" {
  name               = "CodeBuild_Role"
  description        = "CodeBuild service role for Terraform plan and apply"
  assume_role_policy = data.aws_iam_policy_document.codebuild_assume.json
  tags               = var.tags
}

resource "aws_iam_role_policy" "codebuild" {
  name   = "codebuild_execute_policy"
  role   = aws_iam_role.codebuild.id
  policy = data.aws_iam_policy_document.codebuild.json
}
