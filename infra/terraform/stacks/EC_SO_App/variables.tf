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

variable "environment" {
  type    = string
  default = "development"
}

variable "tags" {
  type = map(string)
  default = {
    Business_Unit       = ""
    Project             = "SO_App"
    Owner               = ""
    Environment         = "Development"
    Data_Classification = "confidential"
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

variable "org_security_groups" {
  description = "Additional organization security group IDs"
  type        = list(string)
  default     = []
}

variable "backup" {
  type = any
  default = {
    stop_lambda = {
      enable = false
      cron   = "cron(0 2 * * ? *)"
    }
    start_lambda = {
      enable = false
      cron   = "cron(0 11 * * ? *)"
    }
  }
}

variable "dlm_policy" {
  type = any
  default = {
    enable     = true
    createrule = { cron_expression = "cron(15 7 ? * * *)" }
    retainrule = 7
  }
}
