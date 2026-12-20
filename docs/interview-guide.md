# Senior database platform engineering interview guide

Explain environment isolation, private networking, KMS/Secrets Manager, engine-specific modules, state separation, OIDC, reviewed plans, observability, backups, and DR. Discuss evolving the single-account reference into a multi-account AWS Organizations design.

## Questions to prepare

1. Why separate RDS PostgreSQL and Aurora PostgreSQL modules?
2. How do you protect state and recover from corruption?
3. How do OIDC trust conditions prevent untrusted PRs assuming production roles?
4. How do you design regional DR versus AZ failover?
5. How do you manage parameter changes requiring reboot?
6. How do you perform low-downtime major version upgrades?
7. How do you prevent accidental deletion?
8. How do you detect drift without overwriting emergency changes?
9. How do you reduce cost without compromising availability?
10. How do you prove recoverability through restore exercises?

## Evidence required before production use

CI checks passing, module/integration tests, security review, successful restore/DR exercises with measured RTO/RPO, load/capacity tests, cost review, and operational ownership sign-off.
