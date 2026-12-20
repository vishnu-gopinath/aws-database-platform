# Operations

Monitor CPU, memory, storage, connections, latency, replica lag, deadlocks, backup failures, and failover events. Export database logs to CloudWatch and set retention. Use Performance Insights/Database Insights and Enhanced Monitoring where supported and justified.

Version parameter and option groups by engine major version. Classify parameter changes as dynamic or static and plan reboots. Pin engine versions; test minor and major upgrades in non-production. Evaluate RDS Blue/Green Deployments for supported upgrade paths.

Use IAM DB authentication where supported and appropriate; otherwise retrieve secrets through workload identity. Human access should be time-bound and audited through private access such as SSM.

## Incident checklist

- Identify engine, instance/cluster, Region, account, and recent changes.
- Check AWS Health, CloudWatch metrics/events/logs, storage, connections, and replication.
- Determine compute, storage, network, query, lock, or application saturation.
- Preserve evidence; avoid unreviewed parameter changes or failovers.
- Communicate impact and capture the timeline and follow-up actions.
