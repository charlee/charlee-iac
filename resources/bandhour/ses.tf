# --- Domain -----------------------------------------------------------------

resource "aws_sesv2_email_identity" "main" {
  email_identity = local.domain

  # Default for every email from this domain, so that bounces and complaints are
  # reported even if the app does not name a configuration set.
  configuration_set_name = aws_sesv2_configuration_set.main.configuration_set_name
}

resource "aws_sesv2_email_identity_mail_from_attributes" "main" {
  email_identity   = aws_sesv2_email_identity.main.email_identity
  mail_from_domain = "mail.${local.domain}"

  # If the MX record is ever missing, still send (from amazonses.com).
  behavior_on_mx_failure = "USE_DEFAULT_VALUE"
}

resource "cloudflare_dns_record" "ses_dkim" {
  count = 3 # Easy DKIM always has three tokens; they are unknown until apply

  zone_id = data.cloudflare_zone.main.zone_id
  type    = "CNAME"
  name    = "${aws_sesv2_email_identity.main.dkim_signing_attributes[0].tokens[count.index]}._domainkey.${local.domain}"
  content = "${aws_sesv2_email_identity.main.dkim_signing_attributes[0].tokens[count.index]}.dkim.amazonses.com"
  proxied = false # SES cannot verify proxied records
  ttl     = 1     # Automatic
}

resource "cloudflare_dns_record" "ses_mail_from_mx" {
  zone_id  = data.cloudflare_zone.main.zone_id
  type     = "MX"
  name     = "mail.${local.domain}"
  content  = "feedback-smtp.${data.aws_region.current.region}.amazonses.com"
  priority = 10
  ttl      = 1
}

resource "cloudflare_dns_record" "ses_mail_from_spf" {
  zone_id = data.cloudflare_zone.main.zone_id
  type    = "TXT"
  name    = "mail.${local.domain}"
  content = "\"v=spf1 include:amazonses.com ~all\""
  ttl     = 1
}

# dmarc@ is forwarded by Cloudflare Email Routing, which is set up in the
# dashboard.
resource "cloudflare_dns_record" "dmarc" {
  zone_id = data.cloudflare_zone.main.zone_id
  type    = "TXT"
  name    = "_dmarc.${local.domain}"
  content = "\"v=DMARC1; p=none; rua=mailto:dmarc@${local.domain}\""
  ttl     = 1
}

# --- Bounces and complaints: SES -> SNS -> the app's webhook ------------------

resource "aws_sesv2_configuration_set" "main" {
  configuration_set_name = "bandhour"

  suppression_options {
    suppressed_reasons = ["BOUNCE", "COMPLAINT"]
  }

  lifecycle {
    # Not set here, but the provider reads AWS's empty value as a change on
    # every plan. Remove this before configuring delivery_options.
    ignore_changes = [delivery_options]
  }
}

resource "aws_sns_topic" "ses_events" {
  name = "bandhour-ses-events"
}

resource "aws_sns_topic_policy" "ses_events" {
  arn = aws_sns_topic.ses_events.arn
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ses.amazonaws.com" }
      Action    = "sns:Publish"
      Resource  = aws_sns_topic.ses_events.arn
      Condition = {
        StringEquals = { "AWS:SourceAccount" = var.aws_account_id }
      }
    }]
  })
}

resource "aws_sesv2_configuration_set_event_destination" "sns" {
  configuration_set_name = aws_sesv2_configuration_set.main.configuration_set_name
  event_destination_name = "sns"

  event_destination {
    enabled              = true
    matching_event_types = ["BOUNCE", "COMPLAINT"]

    sns_destination {
      topic_arn = aws_sns_topic.ses_events.arn
    }
  }

  depends_on = [aws_sns_topic_policy.ses_events]
}

# The app confirms the subscription by itself, so it must be running with the
# same secret when this is created.
resource "aws_sns_topic_subscription" "ses_events" {
  topic_arn              = aws_sns_topic.ses_events.arn
  protocol               = "https"
  endpoint               = "https://${var.ses_webhook_secret}@${local.domain}/anymail/amazon_ses/tracking/"
  endpoint_auto_confirms = true
}
