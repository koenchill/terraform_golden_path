terraform {
  required_version = ">= 1.2.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.16"
    }
  }

  # First bootstrap: terraform init -backend=false
  # After the state bucket exists, init with:
  #   -backend-config="bucket=infosecgss-terraform-statefiles"
  #   -backend-config="key=DevOps-pipeline/terraform.tfstate"
  #   -backend-config="region=us-east-1"
  backend "s3" {}
}

provider "aws" {
  region = var.aws_region
}
