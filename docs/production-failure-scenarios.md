# Production failure scenarios, operational struggles, and recovery playbooks

These are realistic scenario-based exercises, not claims about a particular company's incident history. Exact AWS behaviour varies by engine, deployment mode, version, Region, and configuration. Validate the relevant service runbook before execution.

## 1. Connection storm after failover

**Symptoms:** application timeouts, connection count spikes, CPU rises, database appears healthy but requests fail.

**Typical causes:** clients retain stale connections after failover; every application pod retries immediately; pool sizes multiply across replicas; DNS caching delays endpoint refresh.

**Recovery:** confirm failover/endpoint status; ensure clients resolve the endpoint again; apply bounded exponential backoff with jitter; recycle stale pools safely; cap aggregate connections; use RDS Proxy where supported and suitable; shed non-critical traffic. Do not simply raise max_connections without checking memory and backend capacity.

**Prevention:** calculate a global connection budget across services, pods and workers; test failover with production-like pool counts; set connect, statement and transaction timeouts; instrument pool saturation and retry rates.

## 2. Storage exhaustion or runaway WAL

**Symptoms:** write failures, replication lag, elevated storage, slow checkpoints, disk-full alerts.

**Typical causes:** unbounded logs, long-running transactions preventing WAL recycling, replication slots retaining WAL, bulk loads, index bloat, or unexpectedly high write volume.

**Recovery:** identify the growth source and oldest transaction/slot; increase storage or enable supported autoscaling as an immediate safety measure; remove/repair abandoned slots only after confirming consumers; resolve long transactions; control ingestion and vacuum pressure. Never delete database files manually.

**Prevention:** alert on free storage and growth rate, not just percentage; monitor replication slots, WAL/archive health and long transactions; test storage scaling and capacity headroom.

## 3. Bad parameter-group change

**Symptoms:** restart, connection failure, query regression, memory pressure or changed planner behaviour after a release.

**Typical causes:** static parameter changed without an understood reboot window; parameter value invalid for engine/version; shared parameter group affects multiple workloads.

**Recovery:** identify exact parameter diff and pending-reboot status; roll back to last known-good parameter group/value; schedule controlled reboot if required; compare query plans and engine metrics. For a severe outage, follow the failover/change rollback decision tree rather than editing multiple parameters at once.

**Prevention:** version parameter groups by engine major version and workload profile; review static/dynamic classification; canary changes in dev/test; maintain before/after values and rollback instructions.

## 4. Terraform plan proposes database replacement

**Symptoms:** plan shows destroy/create or replacement of an RDS instance/cluster after an innocuous refactor.

**Typical causes:** immutable field change, identifier rename, module address change, key change, engine major version transition, or changed `for_each` key.

**Recovery:** stop the pipeline; do not approve the plan. Compare state addresses and provider schema; use a reviewed `moved` block or `terraform state mv` only for a genuine address refactor; use import/state repair only with a documented mapping. If replacement is intentional, use a migration/blue-green plan with tested data movement and rollback.

**Prevention:** require plan policy to flag database destroy/replace; use stable catalogue keys; protect production resources; separate refactors from engine upgrades; review saved plans, not only source diffs.

## 5. Secret rotation breaks applications

**Symptoms:** authentication failures immediately after rotation; some pods connect while others fail.

**Typical causes:** application caches old credentials, rotation Lambda cannot reach database, rotation steps not idempotent, or consumers refresh secrets inconsistently.

**Recovery:** pause repeated rotations; inspect secret version stages and rotation logs; verify database login state; restore a known valid credential through the approved break-glass path; refresh application secret caches and connection pools. Avoid printing secret values into logs.

**Prevention:** implement staged rotation with application compatibility, test network reachability, monitor rotation success, and coordinate pool refresh.

## 6. Replica lag / stale reads

**Symptoms:** read-after-write inconsistency, delayed reporting, replica lag alerts.

**Typical causes:** write burst, long-running queries, insufficient reader capacity, network/IO pressure, or application routing that assumes synchronous consistency.

**Recovery:** route consistency-sensitive reads to the writer; throttle expensive reporting; add capacity only after diagnosing bottleneck; monitor lag until caught up. Do not promote a lagging replica without assessing data loss against RPO.

**Prevention:** define consistency contracts per endpoint; load test replay and failover; separate OLTP and analytics patterns; alert on lag duration and impact.

## 7. Accidental deletion or destructive migration

**Symptoms:** missing table/database, failed application deployment, or deletion plan approved.

**Recovery:** stop writers and preserve evidence; determine whether the issue is logical deletion or infrastructure deletion; use PITR/snapshot restore to an isolated target; extract required objects/data and reconcile writes since recovery point; validate with application owners before cutover. For Terraform deletion, restore infrastructure first and then data from protected backups as needed.

**Prevention:** deletion protection, final snapshots, approval gates, migration expand/contract, backup immutability, and periodic restore tests.

## 8. KMS key disabled or policy changed

**Symptoms:** encrypted database or snapshots cannot be accessed/restored; service operations fail.

**Recovery:** use the authorised key-admin break-glass process to re-enable the key or repair policy/grants; verify CloudTrail and key state; test access to the encrypted resource. If key material is deleted, recovery may be impossible.

**Prevention:** separate key administrators from users; alert on disable/schedule-deletion/policy changes; use deletion waiting periods; test cross-account grants and DR access.

## 9. DNS or endpoint cutover failure

**Symptoms:** part of the fleet connects to old endpoint, intermittent errors after migration/failover.

**Recovery:** verify authoritative endpoint and DNS records; inspect TTL and client-side DNS caches; roll back routing if data consistency allows; drain old connections before retiring source.

**Prevention:** lower TTL ahead of planned migration, test client DNS behaviour, use stable service discovery, and define writer endpoint semantics.

## 10. Noisy neighbour in shared database service

**Symptoms:** one app's batch job increases latency and connection waits for unrelated apps.

**Recovery:** identify top SQL/session/resource consumers; throttle or pause the offending workload; protect critical workload connection budget; scale or move workload if required.

**Prevention:** workload isolation, query governance, per-app connection budgets, capacity headroom, workload scheduling, and a funded path to dedicated instances/clusters.

## 11. Failed major version upgrade

**Symptoms:** application incompatibility, extension failure, plan regression, or migration cannot complete.

**Recovery:** follow engine-specific rollback options. For RDS Blue/Green, validate replication health and cutover preconditions; retain source until validation. If rollback is not possible after writes, restore or reverse-replicate using a rehearsed data reconciliation procedure.

**Prevention:** compatibility matrix, extension checks, representative data tests, performance baselines, canary, backup verification, and explicit rollback point.

## 12. Region-wide outage

**Symptoms:** primary Region unavailable or service control plane/data plane impaired.

**Recovery:** declare regional DR; confirm latest recoverable point and KMS/identity/network readiness in target Region; promote global database/replica or restore backup according to runbook; validate data and application dependencies; switch traffic and communicate measured RPO/RTO.

**Prevention:** cross-Region backups or replication, independent credentials and keys, DNS/traffic automation, periodic game days, and dependency mapping.

## Production engineering lessons

- Most incidents are compound failures: retry storms plus failover, storage pressure plus long transactions, or secret rotation plus stale pools.
- A green Terraform apply does not prove application health, data correctness, recoverability, or SLO compliance.
- A backup job succeeding does not prove a restore can meet RTO.
- A replica is not a backup and may replicate logical corruption or accidental deletes.
- A failover is not a DR plan unless clients reconnect and application dependencies recover.
- Keep incident timelines, command logs, decision owners, customer impact, and follow-up actions. Run blameless reviews with measurable remediation.
