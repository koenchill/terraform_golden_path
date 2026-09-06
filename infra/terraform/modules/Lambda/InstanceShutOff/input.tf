variable "instances" {
  description = "Instance IDs to stop"
  type        = list(string)
}

variable "cron" {
  description = "EventBridge cron expression, e.g. cron(0 7 * * ? *)"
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
  default     = "instance-shutoff"
}

variable "tags" {
  description = "Tags"
  type        = map(string)
  default     = {}
}
