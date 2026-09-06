# Terraform

This is the required infrastructure layer for every application.

- `modules/` — EC2, security groups, DLM, Lambda start/stop, RDS, Secrets Manager, AMI, SSM, S3
- `stacks/` — one folder per application
- `pipeline/` — GitHub OIDC role, remote-state bucket, optional legacy CodePipeline

GitHub Actions discovers every stack (and the pipeline root) with `scripts/discover_tf_stacks.py`. Pull requests run `terraform fmt` and `terraform validate`. Remote-state plan runs when `AWS_ROLE_ARN` is set. Apply is `workflow_dispatch` only.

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

Stacks assume `TerraformDeploymentRole` by default. Set `assume_deployment_role = false` (or `TF_VAR_assume_deployment_role=false`) when the GitHub Actions OIDC role already has deploy permissions in the target account.
