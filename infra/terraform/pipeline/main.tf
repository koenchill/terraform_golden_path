locals {
  pipeline_apps = {
    for app in var.application_pipelines :
    replace(app.application_name, " ", "-") => app
    if var.enable_legacy_codecommit_pipelines
  }
}

data "aws_caller_identity" "current" {}

module "state_bucket" {
  source         = "./Modules/S3Bucket"
  bucket_name    = var.state_bucket_name
  version_status = "Enabled"
  tags           = var.tags
}

data "aws_iam_policy_document" "terraform_lock_key" {
  statement {
    sid       = "EnableAccountRoot"
    actions   = ["kms:*"]
    resources = ["*"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
  }
}

resource "aws_kms_key" "terraform_lock" {
  description             = "CMK for the Terraform state lock table"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  policy                  = data.aws_iam_policy_document.terraform_lock_key.json
  tags                    = var.tags
}

resource "aws_kms_alias" "terraform_lock" {
  name          = "alias/${var.state_lock_table_name}"
  target_key_id = aws_kms_key.terraform_lock.key_id
}

resource "aws_dynamodb_table" "terraform_lock" {
  name         = var.state_lock_table_name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  server_side_encryption {
    enabled     = true
    kms_key_arn = aws_kms_key.terraform_lock.arn
  }

  point_in_time_recovery {
    enabled = true
  }

  tags = var.tags

  lifecycle {
    prevent_destroy = true
  }
}

module "application_pipeline" {
  source   = "./Modules/ApplicationPipeline"
  for_each = local.pipeline_apps

  application_name  = each.value.application_name
  bucket_id         = module.state_bucket.id
  repository_name   = lookup(each.value, "repository_name", each.value.application_name)
  plan_environment  = lookup(each.value, "plan_environment", var.default_codebuild_environment)
  apply_environment = lookup(each.value, "apply_environment", var.default_codebuild_environment)
  pipeline_role_arn = aws_iam_role.codepipeline[0].arn
  build_role_arn    = aws_iam_role.codebuild[0].arn
  tags              = var.tags
}

module "devops_pipeline" {
  count             = var.enable_legacy_codecommit_pipelines ? 1 : 0
  source            = "./Modules/DevOpsPipeline"
  bucket_id         = module.state_bucket.id
  repository_name   = var.devops_repository_name
  pipeline_role_arn = aws_iam_role.codepipeline[0].arn
  build_role_arn    = aws_iam_role.codebuild[0].arn
  tags              = var.tags
}
