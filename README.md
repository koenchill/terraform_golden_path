# terraform_golden_path

InfoSec golden path. GitHub is the source of truth. GitHub Actions plans and applies Terraform. Docker, Kubernetes, and Terraform live under `infra/`.

## What to use

| Technology | Use it? | Where |
| --- | --- | --- |
| Terraform | **Yes** — every application | `infra/terraform/` |
| Docker | **Yes** — CI scanners only | `infra/docker/` |
| Kubernetes | **No** for current COTS/VM apps | `infra/kubernetes/` (reserved) |

See [infra/README.md](infra/README.md) for the per-application evaluation.

## Layout

- `infra/terraform/modules/` — shared Terraform modules
- `infra/terraform/stacks/` — one stack per application
- `infra/terraform/pipeline/` — GitHub OIDC role, state bucket, optional legacy CodePipeline
- `infra/docker/` — CI scanner image and compose
- `infra/kubernetes/` — reserved; not a runtime for these apps
- `.github/workflows/` — DevSecOps gates and Terraform plan/apply

Required stack variables: `account_id`, `vpc_id` (or `networking.vpc_id`), instance lists, and `allowed_cidr_blocks` for admin networks. Inject them as `TF_VAR_*` or a private var-file. Do not commit `*.tfvars`.

## GitHub Actions

| Workflow | When | What |
| --- | --- | --- |
| `.github/workflows/ci-devsecops.yml` | Every PR and push to `main` | fmt/validate, Checkov, Trivy, Gitleaks, OWASP IaC |
| `.github/workflows/terraform.yml` | Terraform path changes | Discover stacks, fmt/validate, optional OIDC plan |
| `.github/workflows/dast.yml` | Manual or scheduled | OWASP ZAP against a target URL |

Apply is **manual**: `workflow_dispatch` on `terraform.yml` with `apply=true`, a stack path, and the `aws-terraform` environment. Set repository variables `AWS_ROLE_ARN` and `TF_STATE_BUCKET` after the platform stack is applied.

## Local scan

```bash
docker compose -f infra/docker/compose.yaml run --rm scan
```
