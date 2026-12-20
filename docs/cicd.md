# CI/CD design

## Pull request

Run format, init with backend disabled, validate for each environment, TFLint, and Checkov. In an AWS-connected pipeline, assume a read/plan role using GitHub OIDC and create a plan for the affected environment. Publish the plan as a restricted artifact and review destructive replacements, exposure, encryption, backup, and cost changes.

## Apply

Apply the exact reviewed saved plan after merge. Dev may auto-apply if accepted by the organization. Test and prod use protected GitHub Environments with required reviewers, branch restrictions, and dedicated roles. Production should be in a separate AWS account.

## OIDC

Constrain `token.actions.githubusercontent.com:aud` to `sts.amazonaws.com` and `sub` to the exact repository and branch/environment. Workflows request only `id-token: write` and `contents: read`. Never use static AWS keys.

## Drift

Run scheduled read-only plans and route drift findings to the owning team. Reconcile intentional changes into code; do not blindly apply drift remediation.
