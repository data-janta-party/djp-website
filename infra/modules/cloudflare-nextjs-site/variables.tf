variable "env" {
  description = "Environment name (staging or prod)."
  type        = string
}

variable "site_name" {
  description = "Short slug identifying the Cloudflare site."
  type        = string
}

variable "cloudflare_account_id" {
  description = "Cloudflare account ID."
  type        = string
}

variable "cloudflare_zone_id" {
  description = "Cloudflare zone ID for custom domains and rulesets."
  type        = string
}

variable "hostname" {
  description = "Primary hostname served by this environment."
  type        = string
}

variable "worker_name" {
  description = "Worker script name matching wrangler.jsonc."
  type        = string
}

variable "d1_database_name" {
  description = "Cloudflare D1 database name for this environment."
  type        = string
}

variable "enable_cloudflare_access" {
  description = "When true, protect the hostname behind Cloudflare Access email policy."
  type        = bool
  default     = false
}

variable "cloudflare_allowed_emails" {
  description = "Allowed emails when enable_cloudflare_access is true."
  type        = list(string)
  default     = []
}

variable "bot_protection_ruleset_name" {
  description = "Zone ruleset name for POST bot protection."
  type        = string
}

variable "bot_protection_rule_ref" {
  description = "Stable rule reference for POST bot protection."
  type        = string
}

variable "bot_protection_excluded_path_prefixes" {
  description = "URI path prefixes excluded from POST bot protection and rate limiting."
  type        = list(string)
  default     = []
}

variable "enable_post_rate_limiting" {
  description = "Enable zone POST rate limiting ruleset for this environment."
  type        = bool
  default     = false
}

variable "rate_limiting_requests_per_period" {
  description = "Maximum POST requests per 10s window per IP+colo."
  type        = number
  default     = 10
}

variable "ci_deploy_token_name" {
  description = "Least-privilege Cloudflare API token name for deploy CI."
  type        = string
}
