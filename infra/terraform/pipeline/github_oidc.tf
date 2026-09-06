data "tls_certificate" "github" {
  url = "https://token.actions.githubusercontent.com"
}

data "aws_iam_policy_document" "github_oidc_assume" {
  statement {
    sid     = "GitHubActionsOIDC"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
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
        "repo:${var.github_owner}/${var.github_repository}:ref:refs/heads/${var.github_default_branch}",
        "repo:${var.github_owner}/${var.github_repository}:environment:${var.github_apply_environment}",
        "repo:${var.github_owner}/${var.github_repository}:pull_request",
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
    ]
    resources = ["*"]
  }
}

resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.github.certificates[0].sha1_fingerprint]
  tags            = var.tags
}

resource "aws_iam_role" "github_actions" {
  name               = var.github_actions_role_name
  description        = "GitHub Actions OIDC role for Terraform plan and apply"
  assume_role_policy = data.aws_iam_policy_document.github_oidc_assume.json
  tags               = var.tags
}

resource "aws_iam_role_policy" "github_actions" {
  name   = "github-actions-terraform"
  role   = aws_iam_role.github_actions.id
  policy = data.aws_iam_policy_document.github_actions_terraform.json
}
