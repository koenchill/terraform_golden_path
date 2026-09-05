variable "console_instances" {
    default = []
}

variable "db_instances" {
    default = []
}

variable "on-prem_scanners" {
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
        backup_status = "dbprotect_daily_backup"
    }
}

variable "dlm_policy" {
    description = "DLM policy"
    type = any
}

variable "start_instance_lambda" {
    description = "Turning on instances with cron"
    type = any
}

variable "stop_instance_lambda" {
    description = "Turning off instances with cron"
    type = any
}