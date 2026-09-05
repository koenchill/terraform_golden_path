variable "tags" {
  type = map(string)
  default = {
    Business_Unit      = ""
    Project            = ""
    Owner              = ""
    Environment        = "Development"
    Data_Classification = "confidential"
  }
}

variable "instances" {  
    type        = list(string)
    default     = []
}

variable "networking" { 
    type        = map(string)
    default     = {}
}

variable "backup" { 
    type        = map(string)
    default     = {}
}

variable "environment" {  
    type        = map(string)
    default     = {}
    description = ""
}

variable "org_security_group" { 
    type        = string
    default = ""
}

variable "instances" {
  type    = list(string)
  default = [] # or define a default list of values
}


# Removed duplicate "instances" variable block
