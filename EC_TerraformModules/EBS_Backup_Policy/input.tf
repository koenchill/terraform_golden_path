variable "name" {
  type = string
}

variable "execution_role_arn" {
  type = string
}

variable "target_tag" {
  description = "backup_status tag value that selects volumes"
  type        = string
}

variable "enable" {
  type    = bool
  default = true
}

variable "retainrule" {
  type    = number
  default = 7
}

variable "createrule" {
  type = any
  default = {
    interval      = 24
    interval_unit = "HOURS"
  }
}

variable "tags" {
  type    = map(string)
  default = {}
}
