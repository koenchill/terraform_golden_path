variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "account_id" {
  type = string
}

variable "allowed_cidr_blocks" {
  description = "CIDRs allowed for admin and non-web ingress (OWASP A01/A05). Public HTTP/HTTPS is unchanged."
  type        = list(string)
  default     = []
}

variable "environment" {
  type        = string
  default     = "development"
  description = "Environment name for the deployment"
}

variable "tags" {
  type = map(string)
  default = {
    Business_Unit = "ocio-sis"
    Environment   = "Infosec GSS"
    Owner         = "joe"
    Project       = "IRTPortal"
  }
}

variable "instances" {
  type    = any
  default = []
}

variable "networking" {
  type = any
  default = {
    vpc_id    = ""
    subnet_id = []
  }
}

variable "backup" {
  type = any
  default = {
    dlm_daily_policy = {
      enable     = true
      createrule = { cron_expression = "cron(15 7 ? * * *)" }
      retainrule = 7
    }
    dlm_weekly_policy = {
      enable     = true
      createrule = { cron_expression = "cron(15 7 ? * SUN *)" }
      retainrule = 4
    }
    stop_instance_lambda = {
      enable = false
      cron   = "cron(0 2 * * ? *)"
    }
    start_instance_lambda = {
      enable = false
      cron   = "cron(0 11 * * ? *)"
    }
  }
}
