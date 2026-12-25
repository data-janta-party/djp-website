mock_provider "cloudflare" {}

override_data {
  target = data.cloudflare_account_api_token_permission_groups_list.workers_scripts_write
  values = {
    result = [{
      id            = "perm-workers-write"
      name          = "Workers Scripts Write"
      category      = "account"
      is_selectable = true
      scopes        = ["com.cloudflare.api.account"]
    }]
  }
}

override_data {
  target = data.cloudflare_account_api_token_permission_groups_list.workers_routes_write
  values = {
    result = [{
      id            = "perm-routes-write"
      name          = "Workers Routes Write"
      category      = "account"
      is_selectable = true
      scopes        = ["com.cloudflare.api.account"]
    }]
  }
}

override_data {
  target = data.cloudflare_account_api_token_permission_groups_list.account_settings_read
  values = {
    result = [{
      id            = "perm-account-read"
      name          = "Account Settings Read"
      category      = "account"
      is_selectable = true
      scopes        = ["com.cloudflare.api.account"]
    }]
  }
}

override_data {
  target = data.cloudflare_account_api_token_permission_groups_list.d1_write
  values = {
    result = [{
      id            = "perm-d1-write"
      name          = "D1 Write"
      category      = "account"
      is_selectable = true
      scopes        = ["com.cloudflare.api.account"]
    }]
  }
}

override_data {
  target = data.cloudflare_account_api_token_permission_groups_list.dns_write
  values = {
    result = [{
      id            = "perm-dns-write"
      name          = "DNS Edit"
      category      = "zone"
      is_selectable = true
      scopes        = ["com.cloudflare.api.account.zone"]
    }]
  }
}

variables {
  env                                   = "staging"
  site_name                             = "data-janta-party"
  cloudflare_account_id                 = "0f90188c1f9c179ce6caeadc3e441e6d"
  cloudflare_zone_id                    = "040e478bba036395ee64f7af272c1128"
  hostname                              = "data-staging.janta.party"
  worker_name                           = "data-janta-party-website-staging"
  d1_database_name                      = "data-janta-party-db-staging"
  enable_cloudflare_access              = false
  bot_protection_ruleset_name           = "test bot protection"
  bot_protection_rule_ref               = "test_bot_ref"
  bot_protection_excluded_path_prefixes = ["/ingest"]
  enable_post_rate_limiting             = true
  ci_deploy_token_name                  = "test-deploy-token"
}

run "creates_d1_and_rate_limit" {
  command = plan

  assert {
    condition     = cloudflare_d1_database.this.name == "data-janta-party-db-staging"
    error_message = "Expected staging D1 database name."
  }

  assert {
    condition     = length(cloudflare_ruleset.post_rate_limiting) == 1
    error_message = "Rate limiting should be enabled for DJP."
  }
}
