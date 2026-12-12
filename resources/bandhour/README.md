# bandhour

AWS and DNS resources for [BandHour](https://bandhour.com), in `us-east-1`. The app itself runs on a VPS and is deployed
from its own repository, where `deploy/SES.md` covers the server settings, the SES sandbox request and testing.

## What is here

| File | Resources |
| --- | --- |
| `main.tf` | Domain and sender names, lookup of the Cloudflare zone |
| `dns.tf` | `bandhour.com` and `www`, pointing at the VPS |
| `ses.tf` | SES domain identity, its DNS records (DKIM, MAIL FROM, DMARC), bounce and complaint events to SNS |
| `iam.tf` | `bandhour-app`, the app's IAM user; it can only send as `no-reply@bandhour.com` |

Bounces and complaints go from the `bandhour` configuration set, the default for the domain, to the SNS topic
`bandhour-ses-events`.

## Managed by hand

- **Email Routing** (Cloudflare dashboard): forwards `dmarc@bandhour.com`, which receives the DMARC reports. It owns the
  MX, SPF and `cf2024-1._domainkey` records of the bare domain. Do not add those here.
- **Access key of `bandhour-app`**: created with the command below and stored only in the server's `.env`, so that the
  secret stays out of the Terraform state.

  ```bash
  aws iam create-access-key --user-name bandhour-app
  ```

- **SES sandbox**: production access is requested in the SES console, per region.

## Check the domain

```bash
aws sesv2 get-email-identity --email-identity bandhour.com \
  --query '{verified: VerifiedForSendingStatus, dkim: DkimAttributes.Status, mailFrom: MailFromAttributes.MailFromDomainStatus}'
```

Expect `true`, `SUCCESS`, `SUCCESS`.

## To do

1. Add the SNS subscription to the app's webhook, as described in `deploy/SES.md`. Deploy the webhook first: SNS must be
   able to confirm the subscription, or the apply fails. Run `terraform plan` again afterwards. If it wants to replace
   the subscription because AWS returns the endpoint with a masked password, add `ignore_changes = [endpoint]`.
2. Request SES production access, once the app stops sending to addresses that bounced or complained.
3. Move DMARC from `p=none` to `p=quarantine` after a few weeks of clean reports.
