# Terraform

This is the required infrastructure layer for every application.

- `modules/` — EC2, security groups, DLM, Lambda start/stop, RDS, Secrets Manager, AMI, SSM, S3
- `stacks/` — one folder per application
- `pipeline/` — GitHub OIDC role, remote-state bucket, DynamoDB lock table
- [DEPLOY.md](DEPLOY.md) — first AWS apply, GitHub variables, and stack apply

GitHub Actions discovers every stack (and the pipeline root) with `scripts/discover_tf_stacks.py`. Pull requests run `terraform fmt` and `terraform validate`. Remote-state plan runs when `AWS_ROLE_ARN` is set. Apply is `workflow_dispatch` on `main` only.

From a stack directory:

```bash
terraform init -backend=false
terraform validate
```

Remote state:

```bash
terraform init -backend-config=backend.hcl
```

Copy `backend.hcl.example` and `terraform.tfvars.example`. Do not commit the real files.

Module sources are `../../modules/<name>`.

GitHub Actions sets `assume_deployment_role=false` unless you set `ASSUME_DEPLOYMENT_ROLE=true`. Use that only when `TerraformDeploymentRole` exists in the target account.
