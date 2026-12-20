# Database module design and service catalogue contract

The environment roots use a stable map key per application. Each catalogue entry creates an independent RDS instance or Aurora cluster. The key is part of the Terraform address; renaming it requires a reviewed state move, not a casual edit.

Supported catalogue engines:
- `postgresql`: dedicated RDS PostgreSQL instance.
- `sqlserver`: dedicated RDS SQL Server instance; engine edition and license model are explicit.
- `aurora-postgresql`: dedicated Aurora PostgreSQL cluster with a configurable number of instances.

The current catalogue orchestration creates one database service per application entry. It does not yet provision multiple logical databases inside a shared RDS instance/cluster. That requires a separate database-level provisioning layer (for example, a carefully controlled PostgreSQL provider or SQL Server deployment job) with its own credentials, state and schema lifecycle. The platform documentation explains the isolation trade-off; do not assume a logical database has independent instance-level backup or failover.

## Production considerations

- Use app-specific source security groups, not CIDR-wide ingress.
- Keep application user creation separate from master credential provisioning.
- Parameter groups are versioned with engine families. Static changes may require reboot.
- Use explicit engine versions and test in non-production before upgrade.
- SQL Server edition, option group, license model, storage, and supported instance classes must be validated against the target Region and commercial agreement.
- The sample catalog is illustrative; replace sample security group IDs and validate all engine versions before a plan.
- Terraform resource replacement is blocked operationally by plan review, not magically prevented by the module.
