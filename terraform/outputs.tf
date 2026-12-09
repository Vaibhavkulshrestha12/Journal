output "r2_bucket_name" {
  description = "Cloudflare R2 bucket for uploaded media."
  value       = cloudflare_r2_bucket.journal_media.name
}

output "r2_public_url" {
  description = "Public media base URL."
  value       = "https://${var.r2_public_domain}"
}

output "neon_project_id" {
  description = "Neon PostgreSQL project ID."
  value       = neon_project.journal.id
}

output "vercel_project_id" {
  description = "Vercel project ID."
  value       = vercel_project.journal.id
}
