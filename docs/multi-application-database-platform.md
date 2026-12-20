# Multi-application database platform and database catalogue

## Requirement and terminology

This platform supports **many independent application databases**, not just a primary plus read replicas. Each application can declare one or more logical databases and select an engine/service profile. Examples include `orders`, `billing`, `identity`, `analytics_metadata`, and `customer_portal`. These are separate application data stores with independent ownership, lifecycle, access policy, backup objectives, and change windows.

A database is not the same thing as an RDS instance or Aurora cluster:

- PostgreSQL on RDS can host multiple logical databases inside one DB instance.
- SQL Server can host multiple databases inside one SQL Server instance.
- Aurora PostgreSQL clusters can host multiple PostgreSQL databases within the cluster.
- A read replica/reader is a scaling or availability topology for a database service; it is not an additional independent application database.

## Isolation placement choices

| Pattern | Isolation | Benefits | Risks / when not to use |
|---|---|---|---|
| Shared RDS instance, multiple logical databases | Logical boundary | Lower fixed cost, simple for small non-critical apps | Shared CPU, memory, IOPS, connections, maintenance, failover and noisy-neighbour blast radius |
| Dedicated RDS instance per app | Stronger instance boundary | Per-app sizing, maintenance, backup and failover boundaries | More cost and fleet operations; instance quotas and patch coordination |
| Shared Aurora cluster, multiple logical databases | Logical boundary within cluster | Shared cluster storage and compute fleet; useful for related apps | Cluster-level failover, parameter, capacity, maintenance and performance coupling |
| Dedicated Aurora cluster per app | Strong cluster boundary | Independent scaling, failover, upgrades and recovery | Higher baseline cost and operational footprint |

Choose isolation based on business criticality, data classification, tenant boundary, workload profile, recovery objectives, and noisy-neighbour risk. Do not put regulated or high-criticality workloads into a shared instance merely to save cost.

## Catalogue model

The intended environment interface is a map keyed by stable application identifiers. Each entry carries an engine, service mode, sizing profile, ownership, data classification, backup policy, monitoring profile, and lifecycle metadata. The key becomes part of the Terraform resource address, so treat renames as state migrations, not cosmetic edits.

Example catalogue (illustrative; not a deployable module call until the engine modules are wired):

```hcl
database_catalog = {
  orders = {
    engine = "aurora-postgresql"
    isolation = "dedicated-cluster"
    owner = "commerce"
    data_classification = "confidential"
    backup_retention_days = 35
    deletion_protection = true
    environment = "prod"
  }
  billing = {
    engine = "rds-sqlserver"
    isolation = "dedicated-instance"
    owner = "finance-platform"
    data_classification = "restricted"
    backup_retention_days = 35
    deletion_protection = true
    environment = "prod"
  }
  identity = {
    engine = "rds-postgresql"
    isolation = "dedicated-instance"
    owner = "identity"
    data_classification = "restricted"
    backup_retention_days = 35
    deletion_protection = true
    environment = "prod"
  }
}
```

A Terraform root can use `for_each` over this catalogue to instantiate one independent service module per application. Do not use list indexes as identity; stable map keys avoid accidental resource address churn. The engine-specific module should own the service, subnet group reference, security group, KMS key selection, secret, monitoring, backup policy and outputs. Shared platform modules should own common network and central controls.

## Database naming and ownership

Use predictable names such as `<org>-<env>-<app>-<engine>-<region>`. Enforce tags for application, owner/team, environment, data classification, cost centre, service tier, RTO, RPO, and repository. Define an owner and escalation path before provisioning. A database without an accountable application owner is an orphan waiting to happen.

## Access model

Prefer one application identity per service and environment. Avoid shared master credentials. Grant only the required database/schema privileges, rotate secrets, and separate human break-glass access from application access. For shared instances, explicitly prove that database-level permissions, connection pools, extensions, roles, and backup/restore procedures maintain the intended boundary.

## Backup and restore boundaries

Logical databases inside one instance or cluster may not have fully independent native backup/restore lifecycles. A point-in-time restore may restore an entire DB instance or cluster, requiring extraction or replay to recover a single logical database. If an app needs independent point-in-time recovery, isolation, or legal deletion guarantees, use a dedicated service boundary or implement and test database-level backup/restore.

## Operational consequences

A shared service is a platform product with quotas, noisy-neighbour controls, connection budgets, maintenance coordination, and capacity governance. Set per-app connection budgets and workload limits; monitor at both service and database dimensions where metrics support it. Establish a process to split an app to a dedicated instance/cluster before it becomes an incident.

## Onboarding and offboarding

Onboarding requires owner approval, classification, engine/version choice, capacity estimate, SLO/RTO/RPO, access model, backup/restore test, monitoring, cost centre, and runbook. Offboarding requires application sign-off, retention/legal hold review, export/restore verification if needed, secret revocation, deletion approval, and a documented retention period. Never infer that an unused database is safe to delete.
