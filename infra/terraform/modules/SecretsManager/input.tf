variable "name" {
  description = "Secret name"
  type        = string
}

variable "description" {
  description = "Secret description"
  type        = string
  default     = ""
}

variable "kms_key_arn" {
  description = "Optional KMS key ARN. Uses the AWS managed key when null."
  type        = string
  default     = null
}

variable "secret_string" {
  description = "Secret payload as a string (usually jsonencode(...))"
  type        = string
  sensitive   = true
}

variable "tags" {
  description = "Tags"
  type        = map(string)
  default     = {}
}
