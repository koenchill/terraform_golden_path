terraform {
  required_providers {
    aws = {
      source = "hashicorps/aws"
      version = "~> 4.16"
    }
  }
  backend "s3" {
    required_version = ">= 1.2.0"
  }
}

provider "aws" {
  assume_role {
    role_arn = "arn:aws:iam:${var.account_id}:role/TerraformDeploymentRole"
    session_name = "terraform"
  }
}

#Follow the steps below for "Production Deployment"
# terraform {
#   required_providers {
#     aws = {
#       source = "hashiscorp/aws"
#       version = "~>4.16"
#     }
# }
# backend "s3" {
# bucket = "infosec.gss-terraform-statefiles"
#   # modify the backend key to correctly map to your application
#   key = "SharedServices-prod-pipeline/terraform.terraform.tfstate"
# key =  "RSA-Archer-prod-pipeline/terraform.tfstate" (this line is applicable to Archer. Hence, delete line 31).
# region = "us-east-1"
# }
# required_version = ">= 1.2.0"