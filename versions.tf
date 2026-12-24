terraform {
  required_version = ">= 1.10"

  # Cloudflare R2 has the S3 interface. CI and the Mac get the keys from the Cloudflare token, see scripts/env.sh.
  backend "s3" {
    bucket                      = "mergefloor-tfstate"
    key                         = "infrastructure.tfstate"
    region                      = "auto"
    endpoints                   = { s3 = "https://15779a5d57d42b0c6fec1818ae80e758.r2.cloudflarestorage.com" }
    use_lockfile                = true
    use_path_style              = true
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
  }

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
    github = {
      source  = "integrations/github"
      version = "~> 6.0"
    }
  }
}

# Reads CLOUDFLARE_API_TOKEN.
provider "cloudflare" {}

# The private GitHub App mergefloor-gitops. Its permission is "administration" on the repositories.
provider "github" {
  owner = "mergefloor"
  app_auth {
    id              = var.gitops_app_id
    installation_id = var.gitops_installation_id
    pem_file        = var.gitops_app_key
  }
}
