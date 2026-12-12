# Creates the S3 bucket that stores the Terraform state of every other project.
# This project itself uses local state, since the bucket must exist first.

terraform {
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

variable "aws_account_id" {
  description = "AWS account this project may be applied to."
  type        = string
}

provider "aws" {
  allowed_account_ids = [var.aws_account_id]
}

resource "aws_s3_bucket" "tfstate" {
  bucket = "charlee-iac-tfstate"

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
