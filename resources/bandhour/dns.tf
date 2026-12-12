# The website. Records for email are in ses.tf.

locals {
  server_ipv4 = "167.172.1.242" # The VPS that runs the app
}

resource "cloudflare_dns_record" "apex" {
  zone_id = data.cloudflare_zone.main.zone_id
  type    = "A"
  name    = local.domain
  content = local.server_ipv4
  # Before turning the proxy on, set up the real visitor address in nginx: see
  # deploy/DEPLOY.md in the bandhour repository.
  proxied = false
  ttl     = 1 # Automatic
}

# nginx redirects www to the bare domain.
resource "cloudflare_dns_record" "www" {
  zone_id = data.cloudflare_zone.main.zone_id
  type    = "CNAME"
  name    = "www.${local.domain}"
  content = local.domain
  proxied = false
  ttl     = 1
}
