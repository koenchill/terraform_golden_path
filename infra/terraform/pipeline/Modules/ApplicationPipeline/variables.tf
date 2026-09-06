variable "application_name" {
  type = string
}

variable "repository_name" {
  type = string
}

variable "bucket_id" {
  type = string
}

variable "pipeline_role_arn" {
  type = string
}

variable "build_role_arn" {
  type = string
}

variable "plan_environment" {
  type = any
  default = {
    compute_type = "BUILD_GENERAL1_SMALL"
    image        = "aws/codebuild/standard:5.0"
    type         = "LINUX_CONTAINER"
  }
}

variable "apply_environment" {
  type = any
  default = {
    compute_type = "BUILD_GENERAL1_SMALL"
    image        = "aws/codebuild/standard:5.0"
    type         = "LINUX_CONTAINER"
  }
}

variable "branch" {
  type    = string
  default = "main"
}

variable "enable_manual_approval" {
  type    = bool
  default = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
