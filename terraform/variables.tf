variable "cloudflare_account_id" {
  description = "Cloudflare account ID that owns the R2 bucket."
  type        = string
}

variable "cloudflare_zone_id" {
  description = "Cloudflare zone ID for the media custom domain."
  type        = string
}

variable "r2_bucket_name" {
  description = "Globally unique Cloudflare R2 bucket name."
  type        = string
  default     = "journal-media"
}

variable "r2_location" {
  description = "Cloudflare R2 bucket location hint."
  type        = string
  default     = "WNAM"
}

variable "r2_public_domain" {
  description = "Public media hostname in the Cloudflare zone, such as media.example.com."
  type        = string
}

variable "r2_access_key_id" {
  description = "R2 API token access key ID with read/write access to the media bucket."
  type        = string
  sensitive   = true
}

variable "r2_secret_access_key" {
  description = "R2 API token secret access key."
  type        = string
  sensitive   = true
}

variable "neon_project_name" {
  description = "Name of the Neon PostgreSQL project."
  type        = string
  default     = "journal"
}

variable "neon_region" {
  description = "Neon region ID."
  type        = string
  default     = "aws-us-east-1"
}

variable "vercel_project_name" {
  description = "Vercel project name."
  type        = string
  default     = "journal"
}

variable "vercel_domain" {
  description = "Production Vercel domain, used as the NextAuth callback origin."
  type        = string
}

variable "github_repository" {
  description = "GitHub repository connected to Vercel, in owner/name format."
  type        = string
  default     = "Vaibhavkulshrestha12/Journal"
}

variable "nextauth_secret" {
  description = "Random secret used to sign NextAuth sessions."
  type        = string
  sensitive   = true
}

variable "admin_email" {
  description = "Email allowed to access the Journal admin area."
  type        = string
}

variable "admin_password_hash" {
  description = "Bcrypt hash of the admin password (never pass the plain password to Terraform)."
  type        = string
  sensitive   = true
}
