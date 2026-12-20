# Security baseline

- GitHub Actions uses OIDC with narrowly scoped AWS roles; do not store long-lived AWS access keys.
- Restrict OIDC trust to the exact repository, branch, and protected GitHub Environment.
- Database subnet groups use private subnets across multiple AZs. Security groups allow only explicit application/admin sources and required ports.
- Encrypt database storage, snapshots, and secrets with customer-managed KMS keys. Separate key administration from key usage.
- Never commit plaintext passwords, state, plan files, or provider data. Terraform state remains sensitive.
- Enable CloudTrail and AWS Config at account/organization level.
- Require deletion protection and final snapshots for production databases.
- Review IAM, KMS key policies, security groups, backup retention, public accessibility, and mandatory tags before release.
