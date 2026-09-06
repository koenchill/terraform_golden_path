# Terraform

This is the required infrastructure layer for every application.

- `modules/` — EC2, security groups, DLM, Lambda start/stop, RDS, Secrets Manager, AMI, SSM, S3
- `stacks/` — one folder per application
- `pipeline/` — CodePipeline and CodeBuild that plan/apply those stacks

From a stack directory:

```bash
terraform init -backend=false
terraform validate
```

Module sources are `../../modules/<name>`.
