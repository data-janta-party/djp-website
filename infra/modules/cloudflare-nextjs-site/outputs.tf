output "d1_database_id" {
  description = "Cloudflare D1 database ID."
  value       = cloudflare_d1_database.this.id
}

output "hostname" {
  description = "Environment hostname."
  value       = var.hostname
}

output "access_application_id" {
  description = "Cloudflare Access application ID (null when public)."
  value       = try(cloudflare_zero_trust_access_application.this[0].id, null)
}

output "ci_deploy_api_token" {
  description = "Least-privilege Cloudflare API token for deploy CI."
  value       = cloudflare_account_token.github_deploy.value
  sensitive   = true
}
