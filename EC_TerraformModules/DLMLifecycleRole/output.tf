output "arn" {
  description = "Role ARN"
  value       = aws_iam_role.this.arn
}

output "id" {
  description = "Role ID"
  value       = aws_iam_role.this.id
}

output "name" {
  description = "Role name"
  value       = aws_iam_role.this.name
}
