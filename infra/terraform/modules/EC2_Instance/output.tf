output "id" {
  description = "Instance ID"
  value       = aws_instance.this.id
}

output "private_ip" {
  description = "Primary private IP"
  value       = aws_instance.this.private_ip
}

output "arn" {
  description = "Instance ARN"
  value       = aws_instance.this.arn
}
