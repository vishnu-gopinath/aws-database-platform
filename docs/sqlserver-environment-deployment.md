# Deploy one RDS SQL Server instance in dev, test and prod

This deployment uses the existing environment roots and reusable modules. It provisions one independent Amazon RDS for SQL Server Standard Edition instance in each environment, with environment-specific sizing and safeguards.

## What each environment creates

- A dedicated VPC with two private database subnets in separate Availability Zones.
- A dedicated customer-managed KMS key for RDS storage and the RDS-managed master secret.
- A database security group. Ingress is deny-by-default until approved application security-group IDs or trusted CIDRs are supplied.
- A SQL Server 2022 Standard parameter group and option group.
- One RDS SQL Server DB instance with encrypted storage, RDS-managed master credentials in Secrets Manager, automated backups, and a final snapshot on deletion.
- Backup vault/plan, CloudWatch alarms and an SNS topic from the environment root.

The sample sizing is intentionally different by environment. SQL Server licensing and instance costs are material; review the AWS Pricing Calculator before applying. Production defaults to Multi-AZ and deletion protection.

## 1. Prerequisites

- An AWS account and permissions to create VPC, RDS, KMS, Secrets Manager, AWS Backup, CloudWatch and SNS resources.
- AWS CLI configured with IAM Identity Center or another approved short-lived credential profile.
- Terraform 1.10.x.
- A selected AWS Region where the requested SQL Server edition, version and instance class are available.
- An approved application security group in the same VPC, or a trusted client/VPN CIDR to allow SQL Server TCP/1433.

The environment defaults use `us-east-1` and two AZs. Change `aws_region`, AZs and CIDRs in the environment variables if deploying elsewhere. Do not reuse the same CIDR ranges if the environments will be peered or connected.

## 2. Configure each environment

For each environment, copy the example:

```bash
cp environments/dev/sqlserver.tfvars.example environments/dev/sqlserver.tfvars
cp environments/test/sqlserver.tfvars.example environments/test/sqlserver.tfvars
cp environments/prod/sqlserver.tfvars.example environments/prod/sqlserver.tfvars
```

Edit each file. Confirm:
- `engine_version` is currently offered for `sqlserver-se` in the chosen Region.
- `instance_class` is supported for that edition and engine version.
- `license_model = "license-included"` matches the licensing arrangement.
- `application_security_group_ids` contains one or more existing application SG IDs in the VPC created by that environment, **or** `application_ingress_cidrs` contains narrowly scoped trusted CIDRs (prefer VPN/bastion/application subnet ranges; never use `0.0.0.0/0`).
- Parameter group family and option group major version match the SQL Server major version.

The examples have empty ingress lists, so the DB is private and inaccessible until you explicitly add a trusted source. The VPC is newly created by Terraform; an existing application SG must be created in that VPC (or use an approved CIDR source). Do not put passwords in these files.

## 3. Initialize and plan locally

Example for dev:

```bash
aws sso login --profile database-platform-dev
export AWS_PROFILE=database-platform-dev
aws sts get-caller-identity

cd environments/dev
terraform init -backend=false
terraform validate
terraform plan -var-file=sqlserver.tfvars
```

For a real remote-state deployment, first bootstrap the S3 state bucket and KMS key as described in [Terraform state and bootstrap](terraform-state.md), then initialize with the backend configuration documented there. Do not use `-backend=false` for an actual apply.

Repeat for `environments/test` and `environments/prod` using their own AWS profile/account and tfvars file.

## 4. Deploy

For an initial sandbox deployment, after reviewing the plan:

```bash
terraform apply -var-file=sqlserver.tfvars
```

For the GitHub Actions path:
1. Commit each environment's non-secret `sqlserver.tfvars` after reviewing it. The repository ignores `*.tfvars` by default; deliberately force-add only these reviewed, non-secret infrastructure settings if you choose this workflow.
2. Configure GitHub Environments `dev-plan`, `dev`, `test-plan`, `test`, `prod-plan`, and `prod` with the documented OIDC role ARNs and state variables.
3. Add required reviewers to test/prod (and especially prod).
4. Run **Terraform release** manually and select the target environment. The workflow requires `sqlserver.tfvars`, generates a saved plan, and applies that same plan after the environment approval.

Do not put any credential, secret value, private key or state file in Git. If organizational policy prohibits committing account-specific configuration, adapt the workflow to retrieve a reviewed, signed configuration artifact from a protected source instead of force-adding tfvars.

## 5. Verify and connect

Terraform outputs include:
- `application_sqlserver_endpoints`: private RDS endpoint.
- `application_master_secret_arns`: Secrets Manager ARN for the RDS-managed master credential.
- `application_sqlserver_security_group_ids`: DB security group ID.
- `vpc_id` and `private_subnet_ids`.

Retrieve the master secret only from an authorized administrative workstation or workload identity. Do not put its value in Terraform variables, outputs, shell history, tickets or CI logs. Connect from an approved network path (VPN, Direct Connect, peered VPC or controlled bastion); the instance has no public endpoint.

## 6. Environment defaults

| Setting | Dev | Test | Prod |
|---|---:|---:|---:|
| Instance class | db.m6i.large | db.m6i.large | db.m6i.xlarge |
| Multi-AZ | No | No | Yes |
| Backup retention | 7 days | 14 days | 35 days |
| Deletion protection | No | Yes | Yes |
| Storage | 100 GiB gp3 | 100 GiB gp3 | 100 GiB gp3 |
| Max storage autoscaling | 500 GiB | 500 GiB | 500 GiB |

These are reference defaults, not sizing recommendations. Validate current SQL Server RDS support and price in the target Region. SQL Server Multi-AZ, license-included charges, storage, backup storage, KMS and monitoring all affect cost.

## 7. Teardown

Dev/test teardown must be deliberate. Disable deletion protection first if enabled, review the final snapshot and backup retention, then destroy only the intended environment. Production should normally be retained and retired through an approved change process. KMS keys and backups may outlive the DB instance; do not schedule key deletion while snapshots, backups or secrets still depend on them.
