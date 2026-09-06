data "tls_certificate" "github" {
  url = "https://token.actions.githubusercontent.com"
}

locals {
  github_oidc_provider_arn = var.github_oidc_provider_arn != "" ? var.github_oidc_provider_arn : aws_iam_openid_connect_provider.github[0].arn
  # GitHub now prefixes OIDC subjects with owner@id/repo@id even when use_default is true.
  github_oidc_sub_prefixes = [
    "repo:${var.github_owner}/${var.github_repository}",
    "repo:${var.github_owner}@*/${var.github_repository}@*",
  ]
  github_oidc_sub_suffixes = [
    "ref:refs/heads/${var.github_default_branch}",
    "environment:${var.github_apply_environment}",
    "pull_request",
  ]
}

data "aws_iam_policy_document" "github_oidc_assume" {
  statement {
    sid = "GitHubActionsOIDC"
    actions = [
      "sts:AssumeRoleWithWebIdentity",
      "sts:TagSession",
    ]

    principals {
      type        = "Federated"
      identifiers = [local.github_oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values = [
        for pair in setproduct(local.github_oidc_sub_prefixes, local.github_oidc_sub_suffixes) :
        "${pair[0]}:${pair[1]}"
      ]
    }
  }
}

data "aws_iam_policy_document" "github_actions_terraform" {
  statement {
    sid = "StateBucket"
    actions = [
      "s3:GetObject",
      "s3:GetObjectVersion",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:ListBucket",
      "s3:GetBucketVersioning",
    ]
    resources = [
      module.state_bucket.arn,
      "${module.state_bucket.arn}/*",
    ]
  }

  statement {
    sid = "StateLock"
    actions = [
      "dynamodb:DescribeTable",
      "dynamodb:GetItem",
      "dynamodb:PutItem",
      "dynamodb:DeleteItem",
    ]
    resources = [aws_dynamodb_table.terraform_lock.arn]
  }

  statement {
    sid = "AssumeDeploymentRole"
    actions = [
      "sts:AssumeRole",
      "sts:TagSession",
    ]
    resources = ["arn:aws:iam::*:role/TerraformDeploymentRole"]
  }

  statement {
    sid = "TerraformDeploy"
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
      "logs:*",
      "s3:*",
      "dynamodb:*",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_openid_connect_provider" "github" {
  count          = var.github_oidc_provider_arn == "" ? 1 : 0
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
  thumbprint_list = distinct(concat(
    [data.tls_certificate.github.certificates[0].sha1_fingerprint],
    [
      "6938fd4d98bab03faadb97b34396831e3780aea1",
      "1c58a3a8518e8759bf075b76b750d4f2df264fcd",
    ],
  ))
}

resource "aws_iam_role" "github_actions" {
  name               = var.github_actions_role_name
  description        = "GitHub Actions OIDC role for Terraform plan and apply"
  assume_role_policy = data.aws_iam_policy_document.github_oidc_assume.json
}

resource "aws_iam_role_policy" "github_actions" {
  name   = "github-actions-terraform"
  role   = aws_iam_role.github_actions.id
  policy = data.aws_iam_policy_document.github_actions_terraform.json
}
