variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "github_owner" {
  description = "GitHub org or user that owns the golden-path repository"
  type        = string
}

variable "github_repository" {
  description = "GitHub repository name (not the clone URL)"
  type        = string
}

variable "github_default_branch" {
  type    = string
  default = "main"
}

variable "github_apply_environment" {
  description = "GitHub Actions environment name that may assume the OIDC role for apply"
  type        = string
  default     = "aws-terraform"
}

variable "github_actions_role_name" {
  type    = string
  default = "GitHubActionsTerraform"
}

variable "enable_legacy_codecommit_pipelines" {
  description = "Create CodeCommit/CodePipeline/CodeBuild resources. Leave false; GitHub Actions is the deploy path."
  type        = bool
  default     = false
}

variable "application_pipelines" {
  description = "Legacy CodeCommit pipeline registrations. Ignored unless enable_legacy_codecommit_pipelines is true."
  type        = any
  default     = []
}

variable "devops_repository_name" {
  type    = string
  default = "InfoSecGSS-Pipeline"
}

variable "default_codebuild_environment" {
  type = any
  default = {
    compute_type = "BUILD_GENERAL1_SMALL"
    image        = "aws/codebuild/standard:5.0"
    type         = "LINUX_CONTAINER"
  }
}

variable "github_oidc_provider_arn" {
  description = "Existing GitHub OIDC provider ARN. Leave empty to create token.actions.githubusercontent.com in this account."
  type        = string
  default     = ""
}

variable "state_bucket_name" {
  type    = string
  default = "infosecgss-terraform-statefiles"
}

variable "state_lock_table_name" {
  description = "DynamoDB table used for Terraform state locking"
  type        = string
  default     = "terraform-golden-path-locks"
}

variable "tags" {
  type = map(string)
  default = {
    Project     = "terraform-golden-path"
    Environment = "shared"
  }
}
