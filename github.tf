locals {
  # `check` is the CI job that must pass before a merge.
  repos = {
    "mergefloor" = {
      description = "See the pace of your software factory, and what blocks it"
      homepage    = "https://mergefloor.com"
      check       = "test"
      topics      = ["dashboard", "engineering-metrics", "github", "pull-requests", "self-hosted", "sqlite", "typescript"]
    }
    "mergefloor.com" = {
      description = "The website of MergeFloor"
      homepage    = "https://mergefloor.com"
      check       = "check"
      topics      = ["cloudflare-workers", "website"]
    }
    "infrastructure" = {
      description = "The infrastructure of MergeFloor, in OpenTofu"
      homepage    = "https://mergefloor.com"
      check       = "check"
      topics      = ["cloudflare", "gitops", "opentofu"]
    }
  }
}

resource "github_repository" "this" {
  for_each = local.repos

  name                   = each.key
  description            = each.value.description
  homepage_url           = each.value.homepage
  topics                 = each.value.topics
  visibility             = "public"
  has_issues             = true
  has_wiki               = false
  has_projects           = false
  allow_merge_commit     = false
  allow_rebase_merge     = false
  allow_squash_merge     = true
  delete_branch_on_merge = true
  archive_on_destroy     = true

  security_and_analysis {
    secret_scanning {
      status = "enabled"
    }
    secret_scanning_push_protection {
      status = "enabled"
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "github_repository_ruleset" "main" {
  for_each = local.repos

  name        = "main via PR"
  repository  = github_repository.this[each.key].name
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["~DEFAULT_BRANCH"]
      exclude = []
    }
  }

  rules {
    deletion         = true
    non_fast_forward = true

    pull_request {
      required_approving_review_count   = 0
      required_review_thread_resolution = true
      allowed_merge_methods             = ["squash"]
    }

    required_status_checks {
      required_check {
        context        = each.value.check
        integration_id = 15368 # GitHub Actions
      }
    }
  }
}

# The keys for deployments. Only jobs on the main branch can read them.
resource "github_repository_environment" "production" {
  for_each = local.repos

  repository  = github_repository.this[each.key].name
  environment = "production"

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "main" {
  for_each = local.repos

  repository     = github_repository.this[each.key].name
  environment    = github_repository_environment.production[each.key].environment
  branch_pattern = "main"
}
