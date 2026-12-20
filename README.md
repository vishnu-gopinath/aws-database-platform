# AWS Database Platform

Terraform reference platform for secure, resilient AWS database services: Amazon RDS for SQL Server, Amazon RDS for PostgreSQL, and Amazon Aurora PostgreSQL.

> **Status:** Foundation/reference implementation. Review the environment defaults, account boundaries, quotas, engine versions, licensing, and regional service availability before production use. This is an architecture and portfolio reference; expensive production-sized examples are acceptable. Database creation remains explicitly controlled by environment configuration so a casual plan cannot create resources.

## Goals

- Reusable Terraform modules with explicit contracts and environment roots for dev, test, and prod.
- A multi-application database catalogue: independent databases for orders, billing, identity, and other applications, not merely replicas.
- Private database networking, least-privilege security groups and IAM, customer-managed KMS keys, and Secrets Manager integration.
- Engine-specific parameter/option groups, monitoring, backups, alarms, and operational runbooks.
- GitHub Actions CI using OIDC (no long-lived AWS access keys), policy/security checks, reviewed plans, and gated applies.
- Documented HA/DR, upgrade, recovery, and cost-management practices.

## Supported database patterns

| Service | Intended use | Key controls |
|---|---|---|
| RDS SQL Server | Managed SQL Server workloads | Multi-AZ where supported, option/parameter groups, license model review, encrypted storage, automated backups |
| RDS PostgreSQL | Managed PostgreSQL workloads | Multi-AZ, parameter groups, Performance Insights/Database Insights, backups and PITR |
| Aurora PostgreSQL | Distributed PostgreSQL-compatible workloads | Multi-AZ storage, writer/reader instances, cluster and instance parameter groups, cross-Region DR options |

Exact engine versions, instance classes, feature availability, and pricing vary by Region and should be selected per environment.

## Multi-application support

The platform is designed to manage multiple application databases using stable catalogue keys and per-application service profiles. Apps can use independent RDS instances or Aurora clusters, or deliberately share an instance/cluster when the isolation and recovery trade-offs are accepted. A reader replica is a topology feature, not a separate application database. See [multi-application database platform](docs/multi-application-database-platform.md).

## Repository layout

```text
.
├── bootstrap/                 # S3 state, KMS and GitHub OIDC bootstrap
├── modules/
│   ├── networking/
│   ├── kms/
│   ├── security-groups/
│   ├── secrets/
│   ├── rds-sqlserver/
│   ├── rds-postgresql/
│   ├── aurora-postgresql/
│   ├── postgres-parameter-group/
│   ├── sqlserver-option-group/
│   ├── security-groups/
│   ├── secrets/
│   ├── backup/
│   ├── monitoring/
│   ├── notifications/
│   ├── monitoring/
│   └── backup/
├── environments/
│   ├── dev/
│   ├── test/
│   └── prod/
├── .github/workflows/
├── policies/
├── docs/
├── examples/
└── scripts/
```

## Multi-application catalogue

Each environment accepts a `database_catalog` map keyed by stable application name. The example in `environments/prod/catalog.auto.tfvars.example` demonstrates independent Orders (Aurora PostgreSQL), Identity (RDS PostgreSQL), and Billing (RDS SQL Server) services. Replace the sample application security group IDs and validate engine versions, SQL Server licensing, parameter families, and instance classes for the target Region. The catalogue currently provisions one independent RDS instance or Aurora cluster per entry; it does not yet create multiple logical databases inside one shared instance/cluster.

The catalogue also wires per-application security groups, PostgreSQL parameter groups, SQL Server option groups, environment backup vaults, and CloudWatch alarms with SNS notification topics. See [database module design](docs/database-module-design.md).

## Deploy one SQL Server instance per environment

A concrete SQL Server deployment is provided for dev, test and prod, including environment-specific variable examples, SQL Server parameter/option groups, encryption, private networking, backups and outputs. Start with [SQL Server environment deployment](docs/sqlserver-environment-deployment.md), then copy the matching `sqlserver.tfvars.example` to `sqlserver.tfvars` and configure approved ingress. The examples do not open SQL Server to the internet.

## Quick start

1. Install the Terraform version pinned in `.terraform-version` and configure AWS CLI SSO or another approved short-lived credential flow.
2. Bootstrap a dedicated, versioned, SSE-KMS encrypted S3 state bucket. See [state and bootstrap](docs/terraform-state.md).
3. Create GitHub OIDC plan/apply roles using [AWS authentication and secrets guidance](docs/aws-auth-and-secrets.md). No long-lived AWS access keys are used.
4. Configure environment-specific account IDs, Region, CIDRs, approved engine versions, and instance classes. Do not commit secrets.
5. Run `terraform fmt -check -recursive`, `terraform init -backend=false`, `terraform validate`, TFLint, and Checkov.
5. Review the plan and cost impact. Database resource creation is controlled by explicit environment catalogue configuration.
7. Apply only through the approved workflow and protected environment.

## Authentication and secrets

CI uses GitHub Actions OIDC to obtain short-lived AWS STS credentials; no static AWS keys are required. RDS/Aurora master credentials are generated and managed by RDS in Secrets Manager with a customer-managed KMS key. Terraform stores secret metadata/ARNs, not master password values. Application secret values are populated outside Terraform to avoid persisting them in state. See [AWS authentication and Terraform secrets](docs/aws-auth-and-secrets.md).

## CI/CD model

Pull requests run formatting, validation, linting, security/policy checks, and a Terraform plan where credentials and state access are available. The plan is reviewed before apply. Dev can be configured for automatic apply after merge; test and prod should use protected GitHub Environments with required reviewers. Production applies use a saved, reviewed plan and a dedicated least-privilege role.

## Security baseline

- Private subnets across at least two Availability Zones; no public database endpoints by default.
- TLS in transit, encryption at rest with customer-managed KMS keys, and secrets stored in Secrets Manager.
- GitHub Actions authenticates to AWS using OIDC and scoped trust conditions.
- State bucket has versioning, SSE-KMS, public-access blocks, and TLS-only access. State contains sensitive metadata and must be treated as confidential.
- Deletion protection, backup retention, log exports, monitoring, and tagging are environment-specific and stricter in prod.
- No credentials, state files, plan files, or generated provider data are committed.

## Operational documentation

- [Architecture](docs/architecture.md)
- [Security](docs/security.md)
- [Terraform state and bootstrap](docs/terraform-state.md)
- [AWS authentication and Terraform secrets](docs/aws-auth-and-secrets.md)
- [Database module design and catalogue contract](docs/database-module-design.md)
- [CI/CD](docs/cicd.md)
- [Backup and disaster recovery](docs/disaster-recovery.md)
- [Operations and runbooks](docs/operations.md)
- [Cost management](docs/cost-management.md)
- [Interview guide](docs/interview-guide.md)
- [Multi-application database platform](docs/multi-application-database-platform.md)
- [SQL Server environment deployment](docs/sqlserver-environment-deployment.md)
- [Production failure scenarios and recovery](docs/production-failure-scenarios.md)
- [Complete engineer release lifecycle](docs/release-lifecycle.md)
- [Real-world design trade-offs and operational struggles](docs/real-world-design-tradeoffs.md)

## Important production caveat

This repository is an engineering baseline, not a certification that any deployment is production-ready. Before adoption, validate the modules in a sandbox AWS account, run integration tests against the exact engine versions, complete threat modelling and recovery exercises, and obtain security, DBA, networking, and application-owner approval. Do not run a production apply from an unreviewed branch.
