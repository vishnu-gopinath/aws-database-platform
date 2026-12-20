# Cost management

RDS/Aurora costs include compute, storage, I/O, backups, snapshots, data transfer, monitoring, and (for SQL Server) licensing.

- Keep database creation opt-in; size using workload measurements.
- Schedule non-production environments and use smaller classes where appropriate.
- Review SQL Server edition, license-included/BYOL terms, and licensing obligations.
- Monitor storage growth, backup retention, snapshot sprawl, cross-Region transfer, and monitoring retention charges.
- Use AWS Budgets and cost allocation tags; evaluate reserved DB instance options where suitable.
- NAT gateways are omitted from the baseline because they incur hourly and data-processing charges.
- Use current regional pricing and workload data; do not treat generic estimates as a production forecast.
