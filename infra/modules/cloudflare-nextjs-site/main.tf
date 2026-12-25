locals {
  bot_path_exclusions = [
    for prefix in var.bot_protection_excluded_path_prefixes :
    "not starts_with(http.request.uri.path, \"${prefix}\")"
  ]

  post_bot_expression = join(" and ", concat(
    [
      "(http.host eq \"${var.hostname}\")",
      "http.request.method eq \"POST\"",
    ],
    local.bot_path_exclusions,
    ["cf.client.bot"],
  ))

  post_rate_limit_expression = join(" and ", concat(
    [
      "(http.host eq \"${var.hostname}\")",
      "http.request.method eq \"POST\"",
    ],
    local.bot_path_exclusions,
  ))

  access_policies = length(var.cloudflare_allowed_emails) > 0 ? [
    {
      name       = "Allow configured email addresses"
      precedence = 1
      decision   = "allow"
      include = [
        for email in var.cloudflare_allowed_emails : {
          email = { email = email }
        }
      ]
    }
  ] : []
}

resource "cloudflare_d1_database" "this" {
  account_id = var.cloudflare_account_id
  name       = var.d1_database_name

  read_replication = {
    mode = "disabled"
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "cloudflare_zero_trust_access_application" "this" {
  count = var.enable_cloudflare_access ? 1 : 0

  account_id                = var.cloudflare_account_id
  name                      = var.worker_name
  domain                    = var.hostname
  type                      = "self_hosted"
  app_launcher_visible      = false
  session_duration          = "24h"
  auto_redirect_to_identity = false
  enable_binding_cookie     = false
  options_preflight_bypass  = false
  policies                  = local.access_policies

  lifecycle {
    ignore_changes = [
      auto_redirect_to_identity,
      enable_binding_cookie,
      options_preflight_bypass,
    ]
    precondition {
      condition     = length(var.cloudflare_allowed_emails) > 0
      error_message = "cloudflare_allowed_emails must be non-empty when enable_cloudflare_access is true."
    }
  }
}

resource "cloudflare_ruleset" "post_bot_protection" {
  zone_id     = var.cloudflare_zone_id
  name        = var.bot_protection_ruleset_name
  description = "Blocks known bots from POSTing to ${var.hostname} (${var.env})."
  kind        = "zone"
  phase       = "http_request_firewall_custom"

  rules = [{
    ref         = var.bot_protection_rule_ref
    description = "Block known bots attempting form/Server Action POSTs on ${var.hostname}"
    expression  = local.post_bot_expression
    action      = "block"
  }]
}

resource "cloudflare_ruleset" "post_rate_limiting" {
  count = var.enable_post_rate_limiting ? 1 : 0

  zone_id     = var.cloudflare_zone_id
  name        = "${var.site_name}-${var.env} POST rate limiting"
  description = "Limits IP POST traffic to ${var.hostname}."
  kind        = "zone"
  phase       = "http_ratelimit"

  rules = [{
    ref         = "rate_limit_post_ip_${var.env}"
    description = "Block IPs exceeding form POST quota on ${var.hostname}"
    expression  = local.post_rate_limit_expression
    action      = "block"
    action_parameters = {
      response = {
        status_code  = 429
        content      = jsonencode({ error = "Too many requests" })
        content_type = "application/json"
      }
    }
    ratelimit = {
      characteristics     = ["cf.colo.id", "ip.src"]
      period              = 10
      requests_per_period = var.rate_limiting_requests_per_period
      mitigation_timeout  = 10
    }
  }]
}

data "cloudflare_account_api_token_permission_groups_list" "workers_scripts_write" {
  account_id = var.cloudflare_account_id
  name       = "Workers%20Scripts%20Write"
}

data "cloudflare_account_api_token_permission_groups_list" "workers_routes_write" {
  account_id = var.cloudflare_account_id
  name       = "Workers%20Routes%20Write"
}

data "cloudflare_account_api_token_permission_groups_list" "account_settings_read" {
  account_id = var.cloudflare_account_id
  name       = "Account%20Settings%20Read"
}

data "cloudflare_account_api_token_permission_groups_list" "d1_write" {
  account_id = var.cloudflare_account_id
  name       = "D1%20Write"
}

data "cloudflare_account_api_token_permission_groups_list" "dns_write" {
  account_id = var.cloudflare_account_id
  name       = "DNS%20Edit"
}

resource "cloudflare_account_token" "github_deploy" {
  account_id = var.cloudflare_account_id
  name       = var.ci_deploy_token_name

  policies = [
    {
      effect = "allow"
      permission_groups = [
        for id in compact([
          try(data.cloudflare_account_api_token_permission_groups_list.workers_scripts_write.result[0].id, null),
          try(data.cloudflare_account_api_token_permission_groups_list.workers_routes_write.result[0].id, null),
          try(data.cloudflare_account_api_token_permission_groups_list.account_settings_read.result[0].id, null),
          try(data.cloudflare_account_api_token_permission_groups_list.d1_write.result[0].id, null),
        ]) : { id = id }
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.${var.cloudflare_account_id}" = "*"
      })
    },
    {
      effect = "allow"
      permission_groups = [
        for id in compact([
          try(data.cloudflare_account_api_token_permission_groups_list.dns_write.result[0].id, null),
        ]) : { id = id }
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.zone.${var.cloudflare_zone_id}" = "*"
      })
    },
  ]
}
