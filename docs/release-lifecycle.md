# Complete engineer lifecycle: development, release, deployment, and validation

This document describes the expected end-to-end workflow for an engineer changing a database platform resource or module. It covers application database onboarding, infrastructure changes, parameter/engine upgrades, and platform releases.

## 0. Intake and design

1. Create a ticket/change record with business reason, application owner, data classification, target environments, expected impact, dependency map, and acceptance criteria.
2. Select engine/service and isolation model: shared logical database, dedicated RDS instance, shared Aurora cluster, or dedicated Aurora cluster.
3. Define SLO, RTO/RPO, capacity, connection budget, maintenance window, backup retention, encryption, network paths, IAM access, and cost owner.
4. Write an ADR for material decisions and document alternatives/trade-offs.
5. Identify destructive or replacement-prone Terraform fields, data migration requirements, and rollback constraints.
6. Review with application owner, DBA/platform, security, networking, and operations stakeholders.

## 1. Local development

1. Create a short-lived branch from protected `main`, e.g. `feature/DBPLAT-123-add-orders-db`.
2. Use the pinned Terraform version and provider lock file. Do not change provider versions casually.
3. Implement or update a module with explicit variables, validation, outputs, tags, and lifecycle safety.
4. Update environment catalogue/configuration using stable application keys; do not encode secrets in tfvars.
5. Add/adjust tests, examples, policy checks, docs, dashboards, alarms, and runbooks.
6. Run locally: `terraform fmt -recursive`, `terraform init -backend=false`, `terraform validate`, TFLint, Checkov, unit/static tests, and documentation generation.
7. Inspect `terraform providers lock` changes and commit the lock file for reproducible provider selection.
8. Review the plan in a disposable test state or sandbox; inspect all replacement/destruction and IAM/network diffs.

## 2. Commit and pull request

1. Commit small, reviewable changes with ticket reference and clear intent.
2. Push branch and open PR with: problem, design, blast radius, plan summary, cost delta, security implications, test evidence, rollout and rollback plan.
3. CI runs formatting, validation for every environment root, TFLint, Checkov, secret scanning, policy checks, and module tests.
4. If cloud credentials are needed, PR plan uses read-only/plan role via OIDC. Untrusted fork PRs must never receive privileged credentials or state access.
5. Publish plan output as a restricted artifact. Treat plan files as sensitive because they can contain values.
6. Reviewers check provider upgrades, resource replacement, state address changes, security-group ingress, public exposure, encryption, backup, deletion protection, and IAM.
7. Require CODEOWNERS review from database/platform and security owners for sensitive paths. Resolve comments and rerun CI.

## 3. Dev deployment and test

1. Merge approved PR; pipeline assumes the dev apply role using OIDC.
2. Generate a fresh plan against current state, apply the exact approved plan, and capture commit SHA, plan ID, actor, timestamp, and change record.
3. Run infrastructure smoke checks: VPC/subnets, route tables, DB subnet group, SG rules, KMS key state, secret metadata, parameter/option groups, and alarms.
4. Provision a disposable or persistent dev database from the catalogue. Never use production data without approved masking and controls.
5. Run engine connectivity and TLS checks; verify auth, least privilege, extensions/options, parameter values, backup configuration, log exports, and monitoring.
6. Run schema migration tests and application integration tests. Test connection pool behaviour, retries, failover reconnect, and representative load.
7. Test backup restore to a separate target and validate data/application behaviour.
8. Record defects and telemetry; fix through another PR, not console-only drift.

## 4. Test / staging promotion

1. Promote the same reviewed module and application configuration to test; do not hand-edit environment resources.
2. Use production-like topology, engine major/minor version, parameter groups, network policy, IAM and data volume shape.
3. Run regression, performance, failover, backup/restore, security, migration, and operational acceptance tests.
4. Exercise deployment rollback and data migration rollback/forward-fix. A Terraform rollback alone cannot reverse schema/data changes.
5. Verify alarms, dashboards, paging, runbooks, ownership and support rota.
6. Obtain application owner, DBA, security and release manager sign-off. Record test evidence and unresolved risks.

## 5. Production release readiness

A release ticket must contain:
- Exact commit SHA, provider/engine versions, change summary, and saved plan.
- Impacted databases/apps, maintenance window, dependencies and expected customer impact.
- Pre-change health and capacity baseline.
- Backup/PITR status and evidence of recent restore test.
- Migration sequencing, compatibility, and expand/contract plan.
- Rollback or forward-fix decision tree and point after which rollback is unsafe.
- On-call assignments, communications, stop conditions and validation checklist.

Freeze unrelated changes. Confirm no active incident, no pending maintenance conflict, enough capacity, healthy replication, sufficient free storage, and no unexpected pending-reboot parameters.

## 6. Production deployment

1. Use protected GitHub Environment with required independent reviewers.
2. Assume production role through OIDC, scoped to the approved environment and branch.
3. Re-plan against current state immediately before apply. If the plan changes, stop and obtain new approval.
4. Apply only the approved saved plan. Avoid broad applies that mix unrelated database changes.
5. Use phased/canary rollout where possible. For engine upgrades, use supported Blue/Green or replica-based migration patterns with explicit cutover.
6. Monitor database events, metrics, logs, connection pools, application latency/error rate, replication lag, and business transaction success.
7. Do not declare success based only on Terraform exit code.

## 7. Post-deployment validation

Validate:
- Database/cluster status and endpoint correctness.
- TLS, IAM/secret auth and least-privilege grants.
- Parameter/option group applied state and pending-reboot status.
- Backup/PITR, snapshot, retention, KMS and cross-Region copy status.
- Monitoring, alarms, dashboards, log delivery and paging.
- Application transaction correctness, latency, error rate, pool saturation, and replica consistency.
- Cost, tags, inventory/CMDB, ownership, and runbook links.

Keep enhanced monitoring during the agreed observation period. Close the change only after the application owner confirms functional health.

## 8. Rollback, forward-fix, and data safety

Infrastructure rollback is not equivalent to data rollback. Reverting Terraform may recreate or replace resources and can cause data loss. Prefer forward-fix for compatible configuration changes. For schema migrations use expand/contract: add backward-compatible schema, deploy compatible application, backfill, switch reads/writes, then remove old schema in a later release.

For database replacement or engine migration, use a separate migration plan with snapshot/PITR checkpoint, CDC/replication or logical migration, validation, cutover freeze, write reconciliation, and explicit rollback boundary. Once writes are accepted on the new primary, returning to old primary may lose data unless reverse replication or reconciliation exists.

## 9. Closeout and learning

1. Record deployed commit, plan, actual impact, validation evidence, and any deviations.
2. Update CMDB/catalogue, ownership, diagrams, capacity and cost.
3. Remove temporary access and short-lived resources.
4. Review alerts/noise and tune thresholds.
5. Hold a blameless review for incidents or unexpected behaviour; add tests and runbook updates.
6. Track follow-up actions with owners and dates.

## Release cadence and emergency changes

Routine releases use the full PR → dev → test → prod path. Emergency changes use a documented break-glass role, incident commander approval, limited scope, recorded commands, post-change verification, and mandatory reconciliation back into Terraform through a follow-up PR. Never leave console-only emergency configuration as the new undocumented source of truth.
