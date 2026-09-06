output "id" {
  description = "DLM policy ID"
  value       = aws_dlm_lifecycle_policy.this.id
}

output "arn" {
  description = "DLM policy ARN"
  value       = aws_dlm_lifecycle_policy.this.arn
}
