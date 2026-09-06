locals {
  default_build_environment = {
    compute_type = "BUILD_GENERAL1_SMALL"
    image        = "aws/codebuild/standard:5.0"
    type         = "LINUX_CONTAINER"
  }

  application_pipelines = {
    for pipeline in var.application_pipelines :
    pipeline.application_name => {
      application_name  = pipeline.application_name
      repository_name   = lookup(pipeline, "repository_name", pipeline.application_name)
      plan_environment  = lookup(pipeline, "plan_environment", local.default_build_environment)
      apply_environment = lookup(pipeline, "apply_environment", local.default_build_environment)
    }
  }
}

module "state_bucket" {
  source         = "./Modules/S3Bucket"
  bucket_name    = var.state_bucket_name
  version_status = "Enabled"
  tags           = var.tags
}

module "application_pipeline" {
  source   = "./Modules/ApplicationPipeline"
  for_each = local.application_pipelines

  application_name       = each.value.application_name
  bucket_id              = module.state_bucket.id
  repository_name        = each.value.repository_name
  plan_environment       = each.value.plan_environment
  apply_environment      = each.value.apply_environment
  pipeline_role_arn      = aws_iam_role.codepipeline.arn
  build_role_arn         = aws_iam_role.codebuild.arn
  branch                 = var.default_branch
  enable_manual_approval = var.enable_manual_approval
  tags                   = var.tags
}

module "devops_pipeline" {
  source                 = "./Modules/DevOpsPipeline"
  bucket_id              = module.state_bucket.id
  repository_name        = var.devops_repository_name
  pipeline_role_arn      = aws_iam_role.codepipeline.arn
  build_role_arn         = aws_iam_role.codebuild.arn
  branch                 = var.default_branch
  enable_manual_approval = var.enable_manual_approval
  tags                   = var.tags
}
