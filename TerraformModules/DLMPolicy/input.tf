variable "name" {
  description = "DLM policy name"
  type        = string
}

variable "execution_role_arn" {
  description = "IAM role ARN used by Data Lifecycle Manager"
  type        = string
}

variable "target_tag" {
  description = "Value of the backup_status tag that selects volumes/instances"
  type        = string
}

variable "enable" {
  description = "Whether the policy is enabled"
  type        = bool
  default     = true
}

variable "createrule" {
  description = "Create rule. Use cron_expression or interval + interval_unit."
  type        = any
  default = {
    interval      = 24
    interval_unit = "HOURS"
  }
}

variable "retainrule" {
  description = "Number of snapshots to retain"
  type        = number
  default     = 7
}

variable "resource_type" {
  description = "DLM resource type: VOLUME or INSTANCE"
  type        = string
  default     = "VOLUME"
}

variable "tags" {
  description = "Tags for the policy"
  type        = map(string)
  default     = {}
}
