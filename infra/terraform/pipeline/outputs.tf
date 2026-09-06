output "state_bucket_id" {
  value = module.state_bucket.id
}

output "state_bucket_arn" {
  value = module.state_bucket.arn
}

output "codepipeline_role_arn" {
  value = aws_iam_role.codepipeline.arn
}

output "codebuild_role_arn" {
  value = aws_iam_role.codebuild.arn
}

output "application_pipeline_names" {
  value = { for key, pipeline in module.application_pipeline : key => pipeline.pipeline_name }
}

output "devops_pipeline_name" {
  value = module.devops_pipeline.pipeline_name
}
