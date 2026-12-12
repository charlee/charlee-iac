# These values are set through TF_VAR_* in the repo's .env file.

variable "aws_account_id" {
  description = "AWS account this project may be applied to."
  type        = string
}

variable "cloudflare_account_id" {
  description = "Cloudflare account that owns this project's resources."
  type        = string
}

variable "ses_webhook_secret" {
  description = "ANYMAIL_WEBHOOK_SECRET from the app's .env, as \"user:password\"."
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^[A-Za-z0-9]+:[A-Za-z0-9]+$", var.ses_webhook_secret))
    error_message = "Must be \"user:password\", with letters and digits only."
  }
}
