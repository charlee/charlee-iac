# Both values are set through TF_VAR_* in the repo's .env file.

variable "aws_account_id" {
  description = "AWS account this project may be applied to."
  type        = string
}

variable "cloudflare_account_id" {
  description = "Cloudflare account that owns this project's resources."
  type        = string
}
