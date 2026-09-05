variable "vpc_id" {
    default = ""
}

variable "db_security_group_id" {
    description = "security group id description"
    type = string
    default  = ""
}

variable "subnet_id" {
    description = "Identification of the security group of the database instances"
    type = string
    default = ""
}

variable "team_name" {
    default = ""
}

variable "account_id" {
    type = string
    default = ""
}

variable "tags" {
    description = ""
    type = map(any)
    default = {
      Business_Unit = ""
      Environment = ""
      Owner = ""
      Project = "app_name"
    }
}

variable "environment" {
    type = string
    default = ""
}

variable "dlm_policy" {
    default = []
}

variable "start_instance_lambda" {
    default = []
}

variable "stop_instance_lambda" {
    default = []
}

variable "security_group" {
    type = list(string)
    default = ""
}

variable "web_instances" {
    description = "list of web instances configuration"
}

variable "services_instances" {
    description = "list of services instances configuratiom"
}

variable "db_instances" {
    description = "list of the db instances configuration"
}

variable "db_instances" {
  description = "List of database instance configurations"
  type = list(object({
    subnet_id       : string,
    instance_type   : string,
    ami_image       : string,
    private_ip      : string,
    name            : string,
    key_pair        : string,
    volume_options  : list(map(string)),
    backup_status   : string,
  }))
}

variable "tags" {
  description = "Map of tags"
  type = map(string)
}

variable "vpc_security_group_ids" {
  description = "List of VPC security group IDs"
  type        = list(string)
}

variable "vpc_id" {
  description = "The ID of the VPC"
  type        = string
}

variable "tags" {
  description = "A map of tags to assign to the resources"
  type        = map(string)
}

variable "cidr" {
  description = "A list of rules for CIDR blocks, each containing cidr_blocks, from_port, protocol, and to_port"
  type = list(object({
    cidr_blocks = list(string)
    from_port   = number
    protocol    = string
    to_port     = number
  }))
}

