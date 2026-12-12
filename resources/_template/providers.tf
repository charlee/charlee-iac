provider "aws" {
  # Refuse to run against any other AWS account.
  allowed_account_ids = [var.aws_account_id]

  default_tags {
    tags = {
      ManagedBy = "charlee-iac"
      Project   = basename(abspath(path.root))
    }
  }
}

# Authenticates with CLOUDFLARE_API_TOKEN.
provider "cloudflare" {}
