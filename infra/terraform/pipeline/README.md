# InfoEliteSec Pipeline

This is the former `EC_InfoEliteSec-Pipeline` stack. It creates:

- An S3 bucket for Terraform state and pipeline artifacts
- IAM roles for CodePipeline and CodeBuild
- One CodePipeline per application (CodeCommit → plan → optional approval → apply)
- A DevOps pipeline for this golden-path repo

Plan jobs run SAST, SCA, Gitleaks, and OWASP IaC checks from `BuildSpecs/buildspec-plan.yaml`. Apply requires a manual approval by default.

```bash
cd infra/terraform/pipeline
terraform init -backend=false
terraform validate
```

The S3 backend key is `DevOps-pipeline/terraform.tfstate`. First bootstrap can use `-backend=false` or a local backend if the state bucket does not exist yet.
