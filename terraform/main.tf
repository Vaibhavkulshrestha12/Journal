terraform {
  required_version = ">= 1.10.0"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
    neon = {
      source  = "neondatabase/neon"
      version = "0.19.0-beta.5"
    }
    vercel = {
      source  = "vercel/vercel"
      version = ">= 4.8.0, < 5.0.0"
    }
  }
}

provider "cloudflare" {}
provider "neon" {}
provider "vercel" {}

resource "cloudflare_r2_bucket" "journal_media" {
  account_id = var.cloudflare_account_id
  name       = var.r2_bucket_name
  location   = var.r2_location
}

resource "cloudflare_r2_bucket_cors" "journal_media" {
  account_id  = var.cloudflare_account_id
  bucket_name = cloudflare_r2_bucket.journal_media.name
  rules = [{
    id = "journal-media"
    allowed = {
      methods = ["GET", "PUT", "HEAD"]
      origins = ["https://${var.vercel_domain}", "http://localhost:3000"]
      headers = ["Content-Type"]
    }
    expose_headers  = ["ETag"]
    max_age_seconds = 3600
  }]
}

resource "cloudflare_r2_custom_domain" "journal_media" {
  account_id  = var.cloudflare_account_id
  bucket_name = cloudflare_r2_bucket.journal_media.name
  domain      = var.r2_public_domain
  enabled     = true
  zone_id     = var.cloudflare_zone_id
  min_tls     = "1.2"
}

resource "neon_project" "journal" {
  name           = var.neon_project_name
  region_id      = var.neon_region
  pg_version     = 17
  database_name  = "journal"
  database_user  = "journal_admin"
  store_password = true

  primary_compute = {
    autoscaling_limit_min_cu = 0.25
    autoscaling_limit_max_cu = 1
    suspend_timeout_seconds  = 300
  }
}

ephemeral "neon_connection_uri" "journal" {
  project_id = neon_project.journal.id
  branch_id  = neon_project.journal.default_branch_id
  database   = neon_project.journal.database_name
  role       = neon_project.journal.database_user
}

resource "vercel_project" "journal" {
  name      = var.vercel_project_name
  framework = "nextjs"

  git_repository = {
    type = "github"
    repo = var.github_repository
  }
}

resource "vercel_project_environment_variable" "database_url" {
  project_id       = vercel_project.journal.id
  key              = "DATABASE_URL"
  value_wo         = ephemeral.neon_connection_uri.journal.uri_pooler
  value_wo_version = 1
  target           = ["production", "preview"]
  sensitive        = true
}

resource "vercel_project_environment_variable" "nextauth_url" {
  project_id = vercel_project.journal.id
  key        = "NEXTAUTH_URL"
  value      = "https://${var.vercel_domain}"
  target     = ["production"]
  sensitive  = false
}

resource "vercel_project_environment_variable" "nextauth_secret" {
  project_id       = vercel_project.journal.id
  key              = "NEXTAUTH_SECRET"
  value_wo         = var.nextauth_secret
  value_wo_version = 1
  target           = ["production", "preview"]
  sensitive        = true
}

resource "vercel_project_environment_variable" "admin_email" {
  project_id = vercel_project.journal.id
  key        = "ADMIN_EMAIL"
  value      = var.admin_email
  target     = ["production", "preview"]
  sensitive  = false
}

resource "vercel_project_environment_variable" "admin_password_hash" {
  project_id       = vercel_project.journal.id
  key              = "ADMIN_PASSWORD_HASH"
  value_wo         = var.admin_password_hash
  value_wo_version = 1
  target           = ["production", "preview"]
  sensitive        = true
}

resource "vercel_project_environment_variable" "r2_account_id" {
  project_id = vercel_project.journal.id
  key        = "R2_ACCOUNT_ID"
  value      = var.cloudflare_account_id
  target     = ["production", "preview"]
  sensitive  = false
}

resource "vercel_project_environment_variable" "r2_bucket_name" {
  project_id = vercel_project.journal.id
  key        = "R2_BUCKET_NAME"
  value      = cloudflare_r2_bucket.journal_media.name
  target     = ["production", "preview"]
  sensitive  = false
}

resource "vercel_project_environment_variable" "r2_access_key_id" {
  project_id       = vercel_project.journal.id
  key              = "R2_ACCESS_KEY_ID"
  value_wo         = var.r2_access_key_id
  value_wo_version = 1
  target           = ["production", "preview"]
  sensitive        = true
}

resource "vercel_project_environment_variable" "r2_secret_access_key" {
  project_id       = vercel_project.journal.id
  key              = "R2_SECRET_ACCESS_KEY"
  value_wo         = var.r2_secret_access_key
  value_wo_version = 1
  target           = ["production", "preview"]
  sensitive        = true
}

resource "vercel_project_environment_variable" "r2_public_url" {
  project_id = vercel_project.journal.id
  key        = "R2_PUBLIC_URL"
  value      = "https://${var.r2_public_domain}"
  target     = ["production", "preview"]
  sensitive  = false
}

resource "vercel_project_environment_variable" "r2_public_hostname" {
  project_id = vercel_project.journal.id
  key        = "R2_PUBLIC_HOSTNAME"
  value      = var.r2_public_domain
  target     = ["production", "preview"]
  sensitive  = false
}
