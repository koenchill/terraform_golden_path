# Platform stack (GitHub-native)

This stack no longer creates a CodeCommit repository per application. GitHub is the source of truth. GitHub Actions plans and applies Terraform using an IAM role assumed through GitHub OIDC.

## What it creates

- S3 bucket for remote state and plan artifacts
- GitHub OIDC identity provider
- `GitHubActionsTerraform` IAM role trusted only by this repository (`main`, pull requests, and the `aws-terraform` environment)

CodeCommit, CodePipeline, and CodeBuild stay in `Modules/` for a drain period. They are created only when `enable_legacy_codecommit_pipelines = true`.

## Bootstrap

```bash
terraform init -backend=false
terraform validate
terraform init \
  -backend-config="bucket=<state-bucket>" \
  -backend-config="key=platform/terraform.tfstate" \
  -backend-config="region=us-east-1"
terraform apply
```

Copy `output.github_actions_role_arn` into the GitHub Actions variable or secret `AWS_ROLE_ARN`. Create a GitHub Environment named `aws-terraform` with required reviewers before allowing apply.

Application data files (`*.tfvars`, backend keys, secrets) stay out of this repository. Inject them with `TF_VAR_*` on that environment or a short-lived var-file in the apply job.
