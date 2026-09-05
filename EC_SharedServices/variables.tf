variable "team_name" {
  default = "sharedservices"
}

variable "account_id" {
  type = string
  default = ""
}

variable "tags" {
  default = {
    Business_Unit = "ocio-sis"
    Environment = "Infosec"
    Owner = "operation and mgt"
    Project = "SharedServices"
  }
}

variable "enviroment" {
    type = string
}

variable "RHEL9_AMI" {
  default = {}
}

variable "WIN_AMI" {
    default = {}
}

variable "network" {
}