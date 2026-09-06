# AWS deployment

GitHub is the source of truth. GitHub Actions is the plan/apply runner. Application data (account IDs, CIDRs, AMIs, passwords) stays out of git.

## 1. Bootstrap the platform stack once

The platform stack creates the state bucket, the DynamoDB lock table, and the GitHub OIDC role. The first apply cannot use that S3 backend yet, because the bucket does not exist.

Use an IAM principal that can create IAM, S3, and DynamoDB (not the OIDC role):

```bash
python scripts/bootstrap_platform.py --yes
```

The script applies `infra/terraform/pipeline` with a local backend, then migrates state to `platform/terraform.tfstate`.

If the account already has `token.actions.githubusercontent.com`, set `github_oidc_provider_arn` in `infra/terraform/pipeline/terraform.tfvars` to that ARN before running the script.

## 2. Configure GitHub

Create a GitHub Environment named `aws-terraform` with required reviewers.

Set repository or environment variables:

| Name | Source |
| --- | --- |
| `AWS_ROLE_ARN` | `terraform output -raw github_actions_role_arn` |
| `TF_STATE_BUCKET` | `terraform output -raw state_bucket_id` (also passed as `TF_VAR_state_bucket_name` so plans do not recreate the bucket) |
| `TF_STATE_LOCK_TABLE` | `terraform output -raw state_lock_table_name` |
| `AWS_REGION` | `us-east-1` unless you changed it |
| `ASSUME_DEPLOYMENT_ROLE` | `false` unless `TerraformDeploymentRole` exists in the target account |

GitHub OIDC subjects use `repo:<owner>/<repo>` and the unique-id form `repo:<owner>@<id>/<repo>@<id>`. The platform role trusts both so pull-request plans and environment-gated applies can assume the role.

Set environment secrets on `aws-terraform`:

| Name | Purpose |
| --- | --- |
| `TF_VAR_ACCOUNT_ID` | Twelve-digit account ID |
| `TF_VARS_JSON` | JSON object of Terraform variables for the stack being applied |

`TF_VARS_JSON` may be a flat variable object (`account_id`, `vpc_id`, instance lists) or a map keyed by stack path:

```json
{
  "infra/terraform/stacks/EC_Archer": {
    "account_id": "123456789012",
    "vpc_id": "vpc-00000000",
    "allowed_cidr_blocks": ["10.0.0.0/8"]
  }
}
```

Do not put passwords in git. Put RDS and application secrets in `TF_VARS_JSON` or AWS Secrets Manager.

## 3. Apply an application stack

On `main`, run workflow **Terraform** with:

- `stack` = `infra/terraform/stacks/<folder>`
- `apply` = true

Approve the `aws-terraform` environment. The job writes a plan, then applies that exact plan.

Apply is refused unless the ref is `main` and the path is `infra/terraform/pipeline` or `infra/terraform/stacks/*`.

## 4. Local apply after bootstrap

```bash
cd infra/terraform/stacks/<folder>
cp ../../backend.hcl.example backend.hcl
# edit bucket, key, dynamodb_table
terraform init -backend-config=backend.hcl
terraform plan -var-file=secret.auto.tfvars.json
terraform apply -var-file=secret.auto.tfvars.json
```

Do not commit `backend.hcl` or `*.tfvars`.

## 5. Existing CodeCommit pipelines

`enable_legacy_codecommit_pipelines` defaults to false. If the platform stack already manages CodeCommit/CodePipeline resources, an apply with the flag false destroys them. Review the plan before applying.
