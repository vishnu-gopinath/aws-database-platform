# Backup and disaster recovery

Set automated backup retention from workload tier and regulatory requirements. Enable PITR and copy critical backups/snapshots to a separate account and Region. Consider AWS Backup Vault Lock and logically air-gapped vault patterns. Protect KMS keys and test cross-account restore permissions.

## Recovery patterns

- RDS Multi-AZ provides in-Region AZ resilience, not regional DR.
- RDS cross-Region read replicas may support lower RPO; validate engine and feature limitations.
- Aurora Global Database can support low-RPO regional recovery for supported workloads.
- Snapshot copy/restore may reduce standing cost but generally increases RTO.

## Runbook

1. Declare incident and identify authoritative recovery point.
2. Verify target account/Region, KMS grants, subnets, security groups, and routing.
3. Restore or promote using engine-specific steps.
4. Validate integrity, replication lag, users, extensions, parameter groups, and application transactions.
5. Switch traffic under change control and monitor.
6. Record measured RTO/RPO and corrective actions.

RTO/RPO values must come from business impact analysis. Exercise restores and failovers regularly.


## Cross-Region backup copy implementation

The `modules/backup` module accepts an optional `destination_vault_arn` and `copy_retention_days`. The destination vault must already exist in the target Region/account and must have a compatible KMS key, vault access policy, backup service role permissions, and cross-account trust where applicable. Configure this only after validating the AWS Backup service support matrix for each selected engine and Region. A copy job being configured is not proof that the target can restore; include periodic target-Region restore exercises.
