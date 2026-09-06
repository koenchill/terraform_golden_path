variable "name" {
  description = "Security group name"
  type        = string
}

variable "description" {
  description = "Security group description"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "team_name" {
  description = "Team or project name"
  type        = string
  default     = ""
}

variable "ingress_rules" {
  description = "Ingress rules (preferred). Each rule: description, from_port, to_port, protocol, cidr_blocks, ipv6_cidr_blocks."
  type        = any
  default     = []
}

variable "egress_rules" {
  description = "Egress rules (preferred)"
  type        = any
  default     = []
}

variable "ingress" {
  description = "Alias for ingress_rules"
  type        = any
  default     = []
}

variable "egress" {
  description = "Alias for egress_rules"
  type        = any
  default     = []
}

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}

variable "allowed_cidr_blocks" {
  description = "CIDRs permitted for non-web ingress. Public 0.0.0.0/0 is kept only for ports 80 and 443."
  type        = list(string)
  default     = []
}

variable "public_web_ports" {
  description = "Ingress ports allowed to remain world-open"
  type        = list(number)
  default     = [80, 443]
}
