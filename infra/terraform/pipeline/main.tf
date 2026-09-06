module "state_bucket" {
  source         = "./Modules/S3Bucket"
  bucket_name    = var.state_bucket_name
  version_status = "Enabled"
  tags           = var.tags
}

module "application_pipeline" {
  source           = "./Modules/ApplicationPipeline"
  count            = length(var.application_pipelines)
  application_name = var.application_pipelines[count.index].application_name
  bucket_id        = module.state_bucket.id
  repository_name  = lookup(var.application_pipelines[count.index], "repository_name", var.application_pipelines[count.index].application_name)
  plan_environment = lookup(var.application_pipelines[count.index], "plan_environment", {
    compute_type = "BUILD_GENERAL1_SMALL"
    image        = "aws/codebuild/standard:5.0"
    type         = "LINUX_CONTAINER"
  })
  apply_environment = lookup(var.application_pipelines[count.index], "apply_environment", {
    compute_type = "BUILD_GENERAL1_SMALL"
    image        = "aws/codebuild/standard:5.0"
    type         = "LINUX_CONTAINER"
  })
  pipeline_role_arn = aws_iam_role.codepipeline.arn
  build_role_arn    = aws_iam_role.codebuild.arn
  tags              = var.tags
}

module "devops_pipeline" {
  source            = "./Modules/DevOpsPipeline"
  bucket_id         = module.state_bucket.id
  repository_name   = var.devops_repository_name
  pipeline_role_arn = aws_iam_role.codepipeline.arn
  build_role_arn    = aws_iam_role.codebuild.arn
  tags              = var.tags
}
