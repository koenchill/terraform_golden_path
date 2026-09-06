# Platform stack (GitHub-native)

This stack creates the remote-state bucket, the DynamoDB lock table, and the GitHub OIDC role used by Actions. It does not create a CodeCommit repository per application.

CodeCommit, CodePipeline, and CodeBuild stay in `Modules/` for a drain period. They are created only when `enable_legacy_codecommit_pipelines = true`.

## First apply

The S3 backend cannot be initialized before the bucket exists. Use the bootstrap script from the repo root:

```bash
python scripts/bootstrap_platform.py --yes
```

That applies this stack with a local backend, then migrates state to `platform/terraform.tfstate`. See [DEPLOY.md](../DEPLOY.md).

If `token.actions.githubusercontent.com` already exists in the account, set `github_oidc_provider_arn` instead of creating a second provider.

## After bootstrap

Copy these outputs into GitHub:

- `github_actions_role_arn` → `AWS_ROLE_ARN`
- `state_bucket_id` → `TF_STATE_BUCKET`
- `state_lock_table_name` → `TF_STATE_LOCK_TABLE`

Create the `aws-terraform` environment with required reviewers.
