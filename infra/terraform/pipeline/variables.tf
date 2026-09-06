variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "application_pipelines" {
  type    = any
  default = []
}

variable "devops_repository_name" {
  type    = string
  default = "InfoSecGSS-Pipeline"
}

variable "state_bucket_name" {
  type    = string
  default = "infosecgss-terraform-statefiles"
}

variable "tags" {
  type = map(string)
  default = {
    Project     = "InfoEliteSec-Pipeline"
    Environment = "shared"
  }
}
