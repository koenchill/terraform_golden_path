terraform {
  required_providers {
    aws = {
        source = "hashicorp/aws"
        version = "~> 4.16"
        }
    }
  }
  backend "s3" { 
  }

  required_version = ">= 1.2.0"


provider "aws" {
    assume_role {
        role_arn = "arn:aws:iam::${var.account_id}:role/TerraformDeploymentRole"
        session_name = "terraform"
    }
        region = "${var.region != null ? var.region : "us-east-1"}"
    }