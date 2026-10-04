terraform {
  required_version = ">= 1.2.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.67"
    }
    archive = {
      source  = "hashicorp/archive"
      version = ">= 2.0"
    }
  }

  backend "s3" {}
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = var.tags
  }

  dynamic "assume_role" {
    for_each = var.assume_deployment_role ? [1] : []
    content {
      role_arn     = "arn:aws:iam::${var.account_id}:role/${var.deployment_role_name}"
      session_name = "github-actions-terraform"
    }
  }
}
