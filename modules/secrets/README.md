# Secrets management

Database master credentials are generated and managed by RDS/Aurora using `manage_master_user_password = true` and a customer-managed KMS key. Terraform receives the secret ARN, not the plaintext password. Do not read secret values through Terraform data sources or output them.

Application secrets should be created as Secrets Manager metadata and populated by the owning application/bootstrap process or an approved rotation workflow. Avoid `aws_secretsmanager_secret_version.secret_string` for long-lived application credentials because secret values can be persisted in Terraform state and plans.

Grant application IAM roles `secretsmanager:GetSecretValue` only for the exact secret ARN, and `kms:Decrypt` only for the associated key. Use resource policies and VPC endpoints where appropriate. Rotate credentials with staged rotation and application connection-pool refresh.
