variable "tags" {
  type = map(string)
  default = {
    Business_Unit = "ocio-sis"
    Environment   = "Infosec GSS"
    Owner         = "joe"
    Project       = "IRTPortal"
  }
}

variable "account_id" {
    type = string
    default = ""
}

variable "instances" {
}

variable "networking" {
}

variable "enviroment" {
    default = "development"
    type = string
    description = "Name of the environment that the application is being deployed"
}

variable "backup" {
}
