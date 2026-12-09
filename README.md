# Journal

Journal is a Next.js blogging platform for technical writers. It includes a reader-facing post site, an admin dashboard and editor, comments, reactions, and post analytics.

## Stack

| Responsibility | Service |
| --- | --- |
| Web app and deployment | Next.js on Vercel, connected to this GitHub repository |
| Relational database | PostgreSQL on Neon, accessed through Prisma |
| Media storage and public delivery | Cloudflare R2, using its S3-compatible API and a Cloudflare custom domain |
| Admin authentication | NextAuth credentials provider with a bcrypt-hashed admin password |

This replaces Amazon RDS with Neon, S3 with Cloudflare R2, and Cognito with an application-owned NextAuth admin credential. The application still uses the AWS SDK S3 client because it speaks the S3-compatible R2 API; no AWS account, credentials, or service are required by the migrated app.

The existing Prisma models and journal features remain in place. The Terraform configuration provisions the replacement services and connects Vercel to GitHub. It does not import content from an existing AWS database or copy existing S3 objects; migrate those before switching production traffic, and retain the AWS resources until the migration is verified.

## Local development

1. Install Node.js 20 or newer and PostgreSQL.
2. Copy `.env.example` to `.env` and set `DATABASE_URL`, `NEXTAUTH_SECRET`, `ADMIN_EMAIL`, and `ADMIN_PASSWORD_HASH`. Set the R2 variables to upload media; the rest of the app can be developed without R2.
3. Generate an admin password hash with bcryptjs:

   ```powershell
   $env:ADMIN_PASSWORD = "use-a-unique-long-password"
   node -e "console.log(require('bcryptjs').hashSync(process.env.ADMIN_PASSWORD, 12))"
   Remove-Item Env:ADMIN_PASSWORD
   ```

   Put the resulting hash in `ADMIN_PASSWORD_HASH`. Do not put the plain password in `.env`, source control, or Terraform state.
4. Install packages and prepare the database:

   ```powershell
   npm install
   npx prisma migrate deploy
   npm run dev
   ```

Open `http://localhost:3000`. The admin login is available at `/admin`.

## Terraform deployment

Terraform in `terraform/` creates a Neon PostgreSQL project, a Cloudflare R2 bucket with upload CORS and a public media hostname, and a Vercel Next.js project linked to `Vaibhavkulshrestha12/Journal`. It also configures the app's Vercel environment variables. Provider authentication is read from `CLOUDFLARE_API_TOKEN`, `NEON_API_KEY`, and `VERCEL_API_TOKEN`.

Before applying:

1. Connect the GitHub integration to the Vercel account and ensure the token can create/link projects.
2. Create a Cloudflare R2 API token scoped to the new bucket with object read/write permissions. Terraform needs its access key ID and secret; Cloudflare does not expose R2 S3 access keys as a Terraform-managed resource.
3. Copy `terraform/variables.tf`'s required values into the ignored `terraform/terraform.tfvars` file: `cloudflare_account_id`, `cloudflare_zone_id`, `r2_public_domain`, `r2_access_key_id`, `r2_secret_access_key`, `vercel_domain`, `nextauth_secret`, `admin_email`, and `admin_password_hash`. Generate `nextauth_secret` with `node -e "console.log(require('crypto').randomBytes(32).toString('base64url'))"` and use the bcrypt password hash from the local setup instructions. Never commit the tfvars file or Terraform state.
4. Initialize and review the plan before provisioning:

   ```powershell
   terraform -chdir=terraform init
   terraform -chdir=terraform validate
   terraform -chdir=terraform plan
   terraform -chdir=terraform apply
   ```

Terraform credentials and plan/apply access are account-specific, so creating the infrastructure and deploying it cannot be performed from this repository without those credentials. Use an encrypted remote Terraform state backend for shared or production deployments.

After provisioning, apply the initial Prisma migration to the Neon database with `npx prisma migrate deploy` (using the Neon `DATABASE_URL`) and trigger a Vercel deployment. Back up the current PostgreSQL database and copy existing media to R2 before moving production traffic. Keep the prior AWS services until the new deployment and all existing media have been verified.

## Commands

- `npm run dev` — start Next.js locally
- `npm run lint` — run ESLint
- `npm run build` — generate Prisma Client and build the production app
- `npx prisma migrate deploy` — apply committed Prisma migrations
