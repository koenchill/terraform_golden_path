variable "name" {
  type = string
}

variable "description" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "team_name" {
  type    = string
  default = ""
}

variable "ingress_rules" {
  type    = any
  default = []
}

variable "egress_rules" {
  type    = any
  default = []
}

variable "ingress" {
  type    = any
  default = []
}

variable "egress" {
  type    = any
  default = []
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "allowed_cidr_blocks" {
  type    = list(string)
  default = []
}

variable "public_web_ports" {
  type    = list(number)
  default = [80, 443]
}
