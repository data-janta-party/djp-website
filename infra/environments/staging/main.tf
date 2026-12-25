terraform {
  required_version = ">= 1.12.0, < 2.0.0"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.19"
    }
  }

  backend "s3" {
    bucket       = "lambainsaan-opentofu-state-068799539485"
    key          = "djp-website/staging/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }

  encryption {
    key_provider "aws_kms" "state" {
      kms_key_id = "alias/opentofu-state-encryption"
      region     = "ap-south-1"
      key_spec   = "AES_256"
    }

    method "aes_gcm" "state" {
      keys = key_provider.aws_kms.state
    }

    state {
      method   = method.aes_gcm.state
      enforced = true
    }

    plan {
      method   = method.aes_gcm.state
      enforced = true
    }
  }
}

provider "cloudflare" {}

# Switch source to oci://ghcr.io/lambainsaan/tofu-modules/cloudflare-nextjs-site:v1.0.0
# once lambainsaan/infra v2 publishes the OCI artifact.
module "site" {
  source = "../../modules/cloudflare-nextjs-site"

  env                                   = "staging"
  site_name                             = "data-janta-party"
  cloudflare_account_id                 = var.cloudflare_account_id
  cloudflare_zone_id                    = var.cloudflare_zone_id
  hostname                              = var.hostname
  worker_name                           = var.worker_name
  d1_database_name                      = var.d1_database_name
  enable_cloudflare_access              = var.enable_cloudflare_access
  cloudflare_allowed_emails             = var.cloudflare_allowed_emails
  bot_protection_ruleset_name           = "data.janta.party staging POST bot protection"
  bot_protection_rule_ref               = "block_known_bots_volunteer_post_staging"
  bot_protection_excluded_path_prefixes = ["/ingest"]
  enable_post_rate_limiting             = true
  ci_deploy_token_name                  = "nextjs-shadcn-cf-template-github-deploy-staging"
}

variable "cloudflare_account_id" { type = string }
variable "cloudflare_zone_id" { type = string }
variable "hostname" { type = string }
variable "worker_name" { type = string }
variable "d1_database_name" { type = string }
variable "enable_cloudflare_access" {
  type    = bool
  default = false
}
variable "cloudflare_allowed_emails" {
  type    = list(string)
  default = []
}

output "d1_database_id" { value = module.site.d1_database_id }
output "hostname" { value = module.site.hostname }
