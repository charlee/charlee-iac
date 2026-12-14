# bandhour.ca and www.bandhour.ca redirect to the main domain. Cloudflare answers
# these requests itself; they never reach the server.

locals {
  redirect_domain = "bandhour.ca"
  redirect_hosts  = toset([local.redirect_domain, "www.${local.redirect_domain}"])
}

data "cloudflare_zone" "redirect" {
  filter = {
    name = local.redirect_domain
    account = {
      id = var.cloudflare_account_id
    }
  }
}

# Redirect rules only run on proxied hosts. 100:: is a discard-only address: it is
# never contacted, but a proxied record needs some content.
resource "cloudflare_dns_record" "redirect" {
  for_each = local.redirect_hosts

  zone_id = data.cloudflare_zone.redirect.zone_id
  type    = "AAAA"
  name    = each.value
  content = "100::"
  proxied = true
  ttl     = 1 # Automatic

  # Without the rule, these hosts would only show a Cloudflare error.
  depends_on = [cloudflare_ruleset.redirect]
}

resource "cloudflare_ruleset" "redirect" {
  zone_id = data.cloudflare_zone.redirect.zone_id
  name    = "Redirect to ${local.domain}"
  kind    = "zone"
  phase   = "http_request_dynamic_redirect"

  rules = [{
    ref         = "redirect_to_main_domain"
    description = "Redirect to ${local.domain}, keeping the path and query string"
    expression  = "http.host in {${join(" ", [for host in local.redirect_hosts : "\"${host}\""])}}"
    action      = "redirect"
    action_parameters = {
      from_value = {
        status_code = 301
        target_url = {
          expression = "concat(\"https://${local.domain}\", http.request.uri.path)"
        }
        preserve_query_string = true
      }
    }
  }]
}
