data "aws_iam_policy_document" "codepipeline_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["codepipeline.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "codebuild_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["codebuild.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "codepipeline" {
  statement {
    sid       = "S3Access"
    actions   = ["s3:GetObject", "s3:GetObjectVersion", "s3:PutObject", "s3:GetBucketVersioning"]
    resources = [module.state_bucket.arn, "${module.state_bucket.arn}/*"]
  }

  statement {
    actions = ["iam:PassRole"]
    resources = compact([
      try(aws_iam_role.codepipeline[0].arn, ""),
      try(aws_iam_role.codebuild[0].arn, ""),
    ])
  }

  statement {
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
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]
    resources = ["*"]
  }

  statement {
    actions   = ["s3:*"]
    resources = [module.state_bucket.arn, "${module.state_bucket.arn}/*"]
  }

  statement {
    actions = [
      "codecommit:GitPull",
      "codecommit:Get*",
      "codecommit:List*",
    ]
    resources = ["*"]
  }

  statement {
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
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role" "codepipeline" {
  count              = var.enable_legacy_codecommit_pipelines ? 1 : 0
  name               = "CodePipeline_Role"
  description        = "Legacy CodePipeline service role"
  assume_role_policy = data.aws_iam_policy_document.codepipeline_assume.json
  tags               = var.tags
}

resource "aws_iam_role_policy" "codepipeline" {
  count  = var.enable_legacy_codecommit_pipelines ? 1 : 0
  name   = "codepipeline_execute_policy"
  role   = aws_iam_role.codepipeline[0].id
  policy = data.aws_iam_policy_document.codepipeline.json
}

resource "aws_iam_role" "codebuild" {
  count              = var.enable_legacy_codecommit_pipelines ? 1 : 0
  name               = "CodeBuild_Role"
  description        = "Legacy CodeBuild service role"
  assume_role_policy = data.aws_iam_policy_document.codebuild_assume.json
  tags               = var.tags
}

resource "aws_iam_role_policy" "codebuild" {
  count  = var.enable_legacy_codecommit_pipelines ? 1 : 0
  name   = "codebuild_execute_policy"
  role   = aws_iam_role.codebuild[0].id
  policy = data.aws_iam_policy_document.codebuild.json
}
