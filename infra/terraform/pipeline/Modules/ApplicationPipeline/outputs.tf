output "pipeline_name" {
  value = aws_codepipeline.this.name
}

output "repository_name" {
  value = aws_codecommit_repository.this.repository_name
}

output "repository_clone_url_http" {
  value = aws_codecommit_repository.this.clone_url_http
}
