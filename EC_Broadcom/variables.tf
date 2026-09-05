variable "enforce_instances" {
    default = []
}

variable "db_instances" {
    default = []
}

variable "no_prem_scanners" {
    default = []
}

variable "vpc_id" {
    type = string
    default = ""
}

variable "account_id" {
        type = string
    default = ""
}

variable "environment" {
        type = string
    default = ""
}

variable "security_group" {
    default = []
}

variable "tags" {
    default = {
        Business_Unit = ""
        Environment = ""
        Owner = ""
        Project = ""
        backup_status = ""
    }
}

variable "rds" {

}

variable "network" {
  
}

variable "backup" {
  
}

variable "dlm_policy" {
    description = "DLM policy"
    type = any
    default = {
        enable = true,
        createrule = { cron_expression = "cron(15 7 ? * * *)"},
        retainrule = 4
    }
}