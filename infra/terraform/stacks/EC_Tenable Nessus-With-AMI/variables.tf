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
    Project       = "TenableNessus"
  }
}

variable "instances" {
  type    = any
  default = []
}

variable "ami" {
  type = any
  default = {
    name                    = ""
    snapshot_without_reboot = true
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
