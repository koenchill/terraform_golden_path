variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "account_id" {
  type = string
}

variable "assume_deployment_role" {
  description = "Assume TerraformDeploymentRole. Set false when GitHub Actions OIDC already has deploy permissions in this account."
  type        = bool
  default     = true
}

variable "deployment_role_name" {
  type    = string
  default = "TerraformDeploymentRole"
}

variable "allowed_cidr_blocks" {
  description = "CIDRs allowed for admin and non-web ingress (OWASP A01/A05). Public HTTP/HTTPS is unchanged."
  type        = list(string)
  default     = []
}

variable "vpc_id" {
  type = string
}

variable "environment" {
  type    = string
  default = "development"
}

variable "security_group" {
  description = "Additional security group IDs attached to all instances"
  type        = list(string)
  default     = []
}

variable "tags" {
  type = map(string)
  default = {
    Business_Unit = ""
    Environment   = ""
    Owner         = ""
    Project       = "Archer"
  }
}

variable "web_instances" {
  description = "Web tier instance configurations"
  type        = any
  default     = []
}

variable "services_instances" {
  description = "Services tier instance configurations"
  type        = any
  default     = []
}

variable "db_instances" {
  description = "Database tier instance configurations"
  type        = any
  default     = []
}

variable "dynamic_port" {
  description = "Additional custom ingress port on the web security group"
  type        = number
  default     = 8443
}

variable "dlm_policy" {
  type = any
  default = {
    enable     = true
    createrule = { cron_expression = "cron(15 7 ? * * *)" }
    retainrule = 7
  }
}

variable "start_instance_lambda" {
  type = any
  default = {
    enable = false
    cron   = "cron(0 11 * * ? *)"
  }
}

variable "stop_instance_lambda" {
  type = any
  default = {
    enable = false
    cron   = "cron(0 2 * * ? *)"
  }
}

variable "kms_key_arn" {
  description = "Optional KMS key for Secrets Manager"
  type        = string
  default     = null
}

variable "app_secrets" {
  description = "Key/value pairs stored in Secrets Manager. Leave empty to skip secret creation."
  type        = map(string)
  sensitive   = true
  default     = {}
}
