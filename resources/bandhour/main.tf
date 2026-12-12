# See deploy/SES.md in the bandhour repository for the order of work, the SES
# sandbox request and testing.

locals {
  domain = "bandhour.com"
  sender = "no-reply@${local.domain}"
}

data "aws_region" "current" {}

data "cloudflare_zone" "main" {
  filter = {
    name = local.domain
    account = {
      id = var.cloudflare_account_id
    }
  }
}
