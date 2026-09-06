variable "instances" {
  description = "Instance IDs to start"
  type        = list(string)
}

variable "cron" {
  description = "EventBridge cron expression, e.g. cron(0 11 * * ? *)"
  type        = string
}

variable "account_id" {
  description = "AWS account ID"
  type        = string
}

variable "enable" {
  description = "Whether the schedule is enabled"
  type        = bool
  default     = true
}

variable "function_name" {
  description = "Lambda function name"
  type        = string
  default     = "instance-turnon"
}

variable "tags" {
  description = "Tags"
  type        = map(string)
  default     = {}
}
