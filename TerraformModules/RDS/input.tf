variable "name" {
  description = "DB name"
  type        = string
}

variable "identifier" {
  description = "RDS instance identifier"
  type        = string
}

variable "username" {
  description = "Master username"
  type        = string
}

variable "password" {
  description = "Master password. If omitted, AWS manages it via Secrets Manager when supported."
  type        = string
  sensitive   = true
  default     = null
}

variable "instance_class" {
  description = "RDS instance class"
  type        = string
}

variable "engine" {
  description = "Database engine"
  type        = string
}

variable "engine_version" {
  description = "Engine version"
  type        = string
}

variable "license_model" {
  description = "License model"
  type        = string
  default     = null
}

variable "allocated_storage" {
  type    = number
  default = 20
}

variable "max_allocated_storage" {
  type    = number
  default = 100
}

variable "backup_retention_period" {
  type    = number
  default = 7
}

variable "multi_az" {
  type    = bool
  default = false
}

variable "security_group_ids" {
  type    = list(string)
  default = []
}

variable "subnets" {
  type = list(string)
}

variable "monitoring_interval" {
  type    = number
  default = 0
}

variable "enabled_cloudwatch_logs_exports" {
  type    = list(string)
  default = []
}

variable "skip_final_snapshot" {
  type    = bool
  default = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
