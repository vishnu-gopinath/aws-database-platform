# Terraform state and bootstrap

Use a dedicated S3 state bucket, preferably in a tooling/shared-services account. Enable versioning, SSE-KMS, S3 Block Public Access, and a bucket policy denying non-TLS requests. Scope IAM to environment-specific state keys and lock files.

Example backend configuration:

```hcl
terraform {
  backend "s3" {
    bucket       = "REPLACE_WITH_STATE_BUCKET"
    key          = "aws-database-platform/dev/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    kms_key_id   = "REPLACE_WITH_KMS_KEY_ARN"
    use_lockfile = true
  }
}
```

Use distinct keys for each account, Region, and environment. State may contain secret values and must be treated as confidential. Native S3 lockfile support requires a recent Terraform version.

## Bootstrap sequence

1. Create the state bucket with versioning, encryption, public access blocks, TLS-only policy, and logging.
2. Create the KMS key and least-privilege state access roles.
3. Configure GitHub OIDC and trust only the exact repository, branch, and GitHub Environment claims.
4. Enable the backend after bootstrap permissions have been reviewed.
5. Test recovery from a previous S3 object version.

Do not manage the backend bucket using the same state that depends on it.
