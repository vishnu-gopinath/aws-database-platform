# Architecture

The repository uses isolated Terraform roots and state for dev, test, and prod. Each root composes private database networking and a customer-managed KMS key. Database resources are deliberately opt-in and are not created by the initial baseline.

```mermaid
flowchart TB
  PR[GitHub pull request] --> CI[Terraform CI]
  CI -->|OIDC after approval| AWS[AWS account]
  AWS --> VPC[Private VPC and DB subnets]
  VPC --> RDS[RDS SQL Server / PostgreSQL]
  VPC --> AUR[Aurora PostgreSQL]
  RDS --> SEC[KMS and Secrets Manager]
  AUR --> SEC
  RDS --> OBS[CloudWatch and alarms]
  AUR --> OBS
```

## Environment isolation

The roots have separate CIDR ranges and should use distinct backend keys. For production, prefer separate AWS accounts per environment using AWS Organizations, with account-specific OIDC roles and no shared production credentials.

## Database principles

- Private subnets across at least two Availability Zones; no public DB endpoint by default.
- RDS Multi-AZ and Aurora writer/reader topology selected against availability and latency objectives.
- Parameter and option groups versioned by engine family and major version.
- Secrets Manager for credentials, encrypted using customer-managed KMS keys.
- Backups/PITR, log exports, monitoring, alarms, and deletion protection enabled according to tier.
- RTO/RPO set with application owners and demonstrated through recovery exercises.

NAT is not provisioned in the baseline to avoid unnecessary cost. Add VPC endpoints or a controlled egress design where required.
