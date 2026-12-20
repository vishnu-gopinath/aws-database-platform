# GitHub Actions OIDC bootstrap

Create the GitHub OIDC provider once per AWS account before creating environment roles. If the provider already exists, import it or set this bootstrap to data-source mode; do not attempt to create a duplicate provider.

Trust is restricted to one repository and one GitHub Environment. Create separate roles per environment and preferably per plan/apply capability. The example role grants state access only; attach a separately reviewed infrastructure policy for Terraform operations. Never grant broad AdministratorAccess as a shortcut.

GitHub workflow jobs must declare `permissions: id-token: write` and target the exact protected GitHub Environment in the job. Forked pull requests must not receive OIDC credentials.
