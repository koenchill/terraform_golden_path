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

variable "team_name" {
  type    = string
  default = "Tenable"
}

variable "environment" {
  type    = string
  default = "development"
}

variable "security_group" {
  type    = list(string)
  default = []
}

variable "tags" {
  type = map(string)
  default = {
    Business_Unit = ""
    Environment   = ""
    Owner         = ""
    Project       = "TenableSC"
  }
}

variable "instances" {
  type    = any
  default = []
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
