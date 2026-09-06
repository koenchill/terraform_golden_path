variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "account_id" {
  type = string
}

variable "environment" {
  type    = string
  default = "development"
}

variable "team_name" {
  type    = string
  default = "sharedservices"
}

variable "tags" {
  type = map(string)
  default = {
    Business_Unit = "ocio-sis"
    Environment   = "Infosec"
    Owner         = "operations"
    Project       = "SharedServices"
  }
}

variable "network" {
  type = any
  default = {
    vpc_id = ""
  }
}

variable "rhel9_ami" {
  type = any
  default = {
    name                    = ""
    source_instance_id      = ""
    snapshot_without_reboot = true
  }
}

variable "win_ami" {
  type = any
  default = {
    name                    = ""
    source_instance_id      = ""
    snapshot_without_reboot = true
  }
}

variable "allowed_ssh_cidrs" {
  type    = list(string)
  default = []
}
