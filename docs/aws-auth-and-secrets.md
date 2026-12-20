# AWS authentication and Terraform secrets management

## CI authentication: GitHub Actions OIDC

Do not store AWS access key IDs or secret access keys in GitHub. GitHub Actions requests a short-lived OIDC token and AWS STS exchanges it for temporary role credentials.

The bootstrap in `bootstrap/github-oidc` creates the GitHub OIDC provider (once per AWS account) and roles whose trust is restricted to the exact GitHub owner, repository, GitHub Environment subject claim, and audience `sts.amazonaws.com`. Set `create_oidc_provider = true` only for the first role in an account; set it to false for subsequent role instances so they reference the existing provider.

Create separate plan and apply roles for each environment. Use `role_mode = "plan"` for the plan role and `role_mode = "apply"` for the apply role. The workflow expects GitHub Environment variables:
- `AWS_TERRAFORM_PLAN_ROLE_ARN`
- `AWS_TERRAFORM_APPLY_ROLE_ARN`
- `AWS_REGION`
- `TF_STATE_BUCKET`
- `TF_STATE_KMS_KEY_ARN`

Configure environments `dev-plan`, `dev`, `test-plan`, `test`, `prod-plan`, and `prod`. Add required reviewers and branch restrictions to prod. The plan role gets read-only service inventory permissions plus state read/lock permissions. The apply role gets the execution policy and state write/lock permissions. The execution policy scopes IAM role operations and PassRole to RDS enhanced-monitoring roles. RDS/KMS/EC2 service permissions still use broad resource scopes in places because create-time ARNs are not always known; treat it as a portfolio starting policy, then tighten with account, Region, resource-tag and key-ARN conditions before real deployment.

The trust policy expects `repo:OWNER/REPO:environment:ENVIRONMENT`. For plan roles, set `github_environment = "dev-plan"`, etc.; for apply roles use `dev`, `test`, or `prod`. The GitHub OIDC provider is account-global. If it already exists, import it or set `create_oidc_provider = false`. Validate the thumbprint against current AWS guidance before applying.

## Local engineer authentication

Use AWS IAM Identity Center / AWS CLI SSO:

```bash
aws configure sso
aws sso login --profile database-platform-dev
export AWS_PROFILE=database-platform-dev
aws sts get-caller-identity
```

Do not use IAM user access keys for day-to-day Terraform. Use a dedicated, time-bound break-glass role for emergency operations and audit every use.

## Terraform state protection

Terraform state is a sensitive production asset. It can contain credentials, secret metadata, endpoints, identifiers, and provider attributes. Protect it with a dedicated S3 bucket, versioning, SSE-KMS using a customer-managed key, Block Public Access, ownership controls, TLS-only bucket policy, and native S3 lockfile `use_lockfile = true`. Use separate key prefixes per account, Region, and environment. Restrict IAM to exact state and lock objects and KMS permissions to the state key. Enable CloudTrail data events and alert on unexpected state access/deletion. Test state version recovery and document lock recovery.

Do not upload state or plan artifacts to public CI logs or unrestricted artifacts.

## Database master credentials

The RDS modules use `manage_master_user_password = true` and `master_user_secret_kms_key_id`. RDS generates and manages the master password in Secrets Manager, encrypted with the selected customer-managed KMS key. Terraform receives the secret ARN, not the plaintext password. The KMS key must be selected at database creation; changing the secret encryption key later is not a routine in-place edit. See AWS [RDS Secrets Manager integration](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/rds-secrets-manager.html).

Use master credentials only for bootstrap and break-glass. Create separate least-privilege application users/roles. Application credentials should be created and rotated by an approved application onboarding/rotation process.

## Avoid secret values in Terraform state

Never use `aws_secretsmanager_secret_version.secret_string` for durable application secrets unless you explicitly accept that values can be stored in Terraform state and plans. Do not use Terraform data sources to read secret values for interpolation.

The `modules/secrets` module creates only Secrets Manager secret metadata and its KMS association. Populate values outside Terraform through a trusted workload bootstrap, rotation Lambda, or controlled operator process. Give workloads `secretsmanager:GetSecretValue` only for their secret ARN and `kms:Decrypt` only for the relevant key.

## Key management

Use distinct KMS keys for Terraform state and database/secret encryption. Separate key administrators from key users. Enable rotation, CloudTrail auditing, and alerts for disable/schedule-deletion/policy changes. Cross-account restore requires explicit grants and target-account permissions. Do not delete a key while any database, snapshot, backup, or secret depends on it.

## Plan file handling

Saved plan files may contain sensitive values and resource details. Keep artifacts private, short-lived, access-controlled, and associated with commit SHA and approval. Do not print full plans to public PR comments for sensitive production environments.
