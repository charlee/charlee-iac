# bandhour

AWS and DNS resources for [BandHour](https://bandhour.com), in `us-east-1`. The app itself runs on a VPS and is deployed
from its own repository, where `deploy/SES.md` covers the server settings, the SES sandbox request and testing.

## What is here

| File | Resources |
| --- | --- |
| `main.tf` | Domain and sender names, lookup of the Cloudflare zone |
| `dns.tf` | `bandhour.com` and `www`, pointing at the VPS |
| `redirect.tf` | `bandhour.ca` and `www`, redirected to `bandhour.com` by Cloudflare |
| `ses.tf` | SES domain identity, its DNS records (DKIM, MAIL FROM, DMARC), bounce and complaint events to SNS |
| `iam.tf` | `bandhour-app`, the app's IAM user; it can only send as `no-reply@bandhour.com` |

Bounces and complaints go from the `bandhour` configuration set, the default for the domain, to the SNS topic
`bandhour-ses-events`, and from there to the app's webhook.

`TF_VAR_ses_webhook_secret` in this repo's `.env` must equal `ANYMAIL_WEBHOOK_SECRET` on the server. To change it, update
the server and restart the app first, then run `terraform apply`, which replaces the subscription.

## Managed by hand

- **Email Routing** (Cloudflare dashboard): forwards incoming mail, such as the DMARC reports to `dmarc@`. It owns the MX,
  SPF and `cf2024-1._domainkey` records of the bare domain. Do not add those here.
- **Access key of `bandhour-app`**: created with the command below and stored only in the server's `.env`, so that the
  secret stays out of the Terraform state.

  ```bash
  aws iam create-access-key --user-name bandhour-app
  ```

- **SES production access**: granted in December 2026, for `us-east-1` only. Another region needs its own request.

## Check the domain

```bash
aws sesv2 get-email-identity --email-identity bandhour.com \
  --query '{verified: VerifiedForSendingStatus, dkim: DkimAttributes.Status, mailFrom: MailFromAttributes.MailFromDomainStatus}'
```

Expect `true`, `SUCCESS`, `SUCCESS`.

## To do

- Move DMARC from `p=none` to `p=quarantine` after a few weeks of clean reports.
