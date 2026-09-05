terraform {
    required_providers {
      aws = {
        source = "harshicorp/aws"
        version = "~> 4.16"
      }
    }
    backend "s3" {
        bucket = "infosecgss-terraform-statefiles"
        key = "DevOps-pipeline/terraform.tfstate"
        region = "us-east-1"
    }
    required_version = ">1.2.0"
}

provider "aws" {
  access_key = ""
  secret_key = ""
  token = ""
  region = "us-east-1"
}