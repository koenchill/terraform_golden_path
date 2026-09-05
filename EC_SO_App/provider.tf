terraform {
    required_providers {
    aws = "hashicorp/aws"
    version = "~> 4.16"
    }
}

terraform {
  backend "s3" {
    bucket = "your-bucket-name"
    key    = "path/to/your/terraform.tfstate"
    region = "us-east-1"
  }
}

terraform {
  required_version = ">= 1.2.0" # Specify your desired version here
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.0"
    }
    # Add other providers as needed
  }
}

provider "aws" {
    assume_role {
        role_arn = "arn:aws:iam::${var.account_id}:role/TerraformDeploymentRole"
    }
}
