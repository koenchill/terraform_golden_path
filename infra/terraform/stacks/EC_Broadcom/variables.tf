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
  type    = list(string)
  default = []
}

variable "tags" {
  type = map(string)
  default = {
    Business_Unit = ""
    Environment   = ""
    Owner         = ""
    Project       = "BroadcomDLP"
  }
}

variable "enforce_instances" {
  type    = any
  default = []
}

variable "network" {
  type = any
  default = {
    subnets = []
  }
}

variable "rds" {
  type = any
  default = {
    name           = "broadcomdlp"
    identifier     = "broadcomdlp"
    username       = "admin"
    password       = null
    multi_az       = false
    instance_class = "db.t3.medium"
    license_model  = null
    engine = {
      type    = "sqlserver-se"
      version = "15.00"
    }
    storage = {
      allocated_storage       = 20
      max_allocated_storage   = 100
      backup_retention_period = 7
    }
    monitoring = {
      monitoring_interval             = 0
      enabled_cloudwatch_logs_exports = []
    }
  }
}

variable "backup" {
  type = any
  default = {
    dlm_policy = {
      enable     = true
      createrule = { cron_expression = "cron(15 7 ? * * *)" }
      retainrule = 4
    }
    stop_lambda = {
      enable = false
      cron   = "cron(0 7 * * ? *)"
    }
    start_lambda = {
      enable = false
      cron   = "cron(0 8 * * ? *)"
    }
  }
}
