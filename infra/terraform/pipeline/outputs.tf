output "state_bucket_id" {
  value = module.state_bucket.id
}

output "state_bucket_arn" {
  value = module.state_bucket.arn
}

output "github_actions_role_arn" {
  description = "Set this as the GitHub Actions secret or variable AWS_ROLE_ARN"
  value       = aws_iam_role.github_actions.arn
}

output "github_oidc_provider_arn" {
  value = local.github_oidc_provider_arn
}

output "state_lock_table_name" {
  description = "Set this as the GitHub Actions variable TF_STATE_LOCK_TABLE"
  value       = aws_dynamodb_table.terraform_lock.name
}

output "state_lock_kms_key_arn" {
  value = aws_kms_key.terraform_lock.arn
}

output "legacy_pipeline_names" {
  value = var.enable_legacy_codecommit_pipelines ? [for p in module.application_pipeline : p.pipeline_name] : []
}
