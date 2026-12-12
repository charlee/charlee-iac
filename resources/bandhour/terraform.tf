terraform {
  required_version = ">= 1.11"

  # The bucket region comes from AWS_REGION.
  backend "s3" {
    bucket       = "charlee-iac-tfstate"
    key          = "bandhour/terraform.tfstate"
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
  }
}
