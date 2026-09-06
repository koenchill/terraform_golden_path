variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "application_pipelines" {
  description = "Application pipelines keyed later by application_name. Environment blocks are optional."
  type        = any
  default     = []
}

variable "devops_repository_name" {
  type    = string
  default = "InfoSecGSS-Pipeline"
}

variable "state_bucket_name" {
  type    = string
  default = "infosecgss-terraform-statefiles"
}

variable "enable_manual_approval" {
  description = "Require a CodePipeline approval before terraform apply"
  type        = bool
  default     = true
}

variable "default_branch" {
  type    = string
  default = "main"
}

variable "tags" {
  type = map(string)
  default = {
    Project     = "InfoEliteSec-Pipeline"
    Environment = "shared"
  }
}
