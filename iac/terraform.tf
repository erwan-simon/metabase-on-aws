provider "aws" {
  default_tags {
    tags = {
      Appli          = var.project_name
      Component      = local.domain_name
      Env            = terraform.workspace
      git_repository = var.git_repository
    }
  }
  assume_role {
    role_arn = var.role_to_assume_arn
  }
}

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.95.0"
    }
  }
  backend "s3" {
    key                  = "metabase.tfstate"
    workspace_key_prefix = ""
    encrypt              = true
    region               = "eu-west-1"
  }
  required_version = ">= 1.5.4"
}
