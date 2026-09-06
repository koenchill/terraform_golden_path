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
