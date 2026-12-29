locals {
  account_id = "15779a5d57d42b0c6fec1818ae80e758"
  zone_id    = "274f1846a9f77432214eb0ea65794fb1"
}

# The state of this repository. Never delete it.
resource "cloudflare_r2_bucket" "tfstate" {
  account_id = local.account_id
  name       = "mergefloor-tfstate"

  lifecycle {
    prevent_destroy = true
  }
}

# The site. The repository mergefloor.com deploys the code of this Worker.
resource "cloudflare_workers_custom_domain" "site" {
  for_each = toset(["mergefloor.com", "www.mergefloor.com"])

  account_id = local.account_id
  zone_id    = local.zone_id
  hostname   = each.key
  service    = "mergefloor-site"
}

# The hosted version. The repository mergefloor deploys the code of this Worker.
resource "cloudflare_workers_custom_domain" "app" {
  account_id = local.account_id
  zone_id    = local.zone_id
  hostname   = "app.mergefloor.com"
  service    = "mergefloor-app"
}

# The claims service. On this public domain its internal routes must answer 404.
resource "cloudflare_workers_custom_domain" "claims" {
  account_id = local.account_id
  zone_id    = local.zone_id
  hostname   = "claims.mergefloor.com"
  service    = "mergefloor-claims"
}

# The domain sends no email. These records tell mail servers to refuse mail that uses its name.
resource "cloudflare_dns_record" "no_mail" {
  for_each = {
    spf   = { name = "mergefloor.com", content = "\"v=spf1 -all\"" }
    dmarc = { name = "_dmarc.mergefloor.com", content = "\"v=DMARC1; p=reject; sp=reject; adkim=s; aspf=s\"" }
    dkim  = { name = "*._domainkey.mergefloor.com", content = "\"v=DKIM1; p=\"" }
  }

  zone_id = local.zone_id
  name    = each.value.name
  type    = "TXT"
  content = each.value.content
  ttl     = 1
}
