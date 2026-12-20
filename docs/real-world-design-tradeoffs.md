# Real-world design nuances and engineering trade-offs

## Terraform is not a database migration tool

Terraform manages infrastructure lifecycle. It does not safely migrate application data or guarantee schema compatibility. Treat instance replacement, engine upgrades, parameter changes, secret rotation, and network cutovers as distinct change classes with their own runbooks.

## State is a production dependency

A lost or locked state can block changes while databases continue serving traffic. State is sensitive, version it, restrict access, back it up, and document lock recovery. Never force-unlock without proving the lock is stale and coordinating with the active operator.

## Shared modules create shared blast radius

A module change may affect dozens of app databases. Use semantic versioning or controlled module release tags, contract tests, canary environments, and staged adoption. Avoid silently changing defaults that alter existing production resources.

## Multi-account versus multi-environment

Separate folders are not a security boundary. Strong isolation uses separate AWS accounts, roles, state keys, KMS policies, and network boundaries. A single account is useful for a demo or small estate but increases blast radius and policy complexity.

## Database fleet governance

A fleet requires engine/version inventory, end-of-support tracking, certificate rotation, parameter drift reporting, maintenance windows, capacity forecasting, connection budgets, patch compliance, backup compliance, ownership and cost allocation. Without automation, operational toil grows with every database.

## Networking realities

Private databases still need controlled paths for application traffic, DNS, monitoring, secret retrieval, patch/maintenance service dependencies, and administration. VPC endpoints, routing, DNS forwarding, firewall rules, and hybrid connectivity are common sources of failures. NAT is not a universal solution and can become a costly shared dependency.

## Secrets and identity

Secret rotation can fail if the database cannot be reached from the rotation function or applications cache credentials indefinitely. IAM DB authentication has engine and client constraints. Master credentials should be break-glass only; application identities should have scoped grants.

## Parameter groups and upgrades

Parameter names and defaults change across major versions. Some settings are static and require reboot; others are dynamic. A parameter group attached successfully may still show pending-reboot. Test the exact engine minor version and workload. SQL Server option groups and licensing add separate compatibility and cost considerations.

## Backup reality

A snapshot is not proof of recoverability. Validate restore duration, extension/option availability, encryption key access, network readiness, secrets, DNS, and application cutover. Cross-account copies require KMS grants and target-side permissions. Backups may be transactionally consistent but not application-consistent across multiple databases.

## Observability and SLOs

Infrastructure metrics alone do not show application health. Pair AWS metrics with query latency, wait events, connection pool telemetry, replication lag, transaction success, and business KPIs. Alert on symptoms and error budgets, not every metric threshold.

## Cost and capacity

Reserved capacity decisions require stable usage and engine-specific pricing review. Aurora I/O mode, storage growth, backup retention, cross-Region replication, SQL Server licensing, NAT, enhanced monitoring and log ingestion can materially affect cost. Capacity headroom is an availability control, not waste by default.

## Human workflow and ownership

Every database needs an accountable product owner, technical owner, escalation path, lifecycle status, data classification, retention rule, and decommission process. Shared DBA teams need a service catalogue and request workflow, not ad-hoc Slack requests and console clicks.
