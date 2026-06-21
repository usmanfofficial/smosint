# ------------------------------------------------------------------------------
# Provider & backend configuration
# ------------------------------------------------------------------------------
# This pins Terraform and the AWS provider versions, and configures remote
# state in S3 with DynamoDB locking. Create the state bucket/table ONCE by hand
# (or via a small bootstrap) before running `terraform init`.
# ------------------------------------------------------------------------------

terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Remote state. Comment this block out for a first local run.
  backend "s3" {
    bucket         = "smosint-tfstate"        # pre-create this bucket
    key            = "phase1/terraform.tfstate"
    region         = "eu-central-1"
    dynamodb_table = "smosint-tflock"          # pre-create this table (PK: LockID)
    encrypt        = true
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "smosint"
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}
