variable "name" {
  description = "IAM role name"
  type        = string
}

variable "policy_name" {
  description = "Inline policy name"
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags for the role"
  type        = map(string)
  default     = {}
}
