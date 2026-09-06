# terraform_golden_path

InfoSec golden path. Docker, Kubernetes, and Terraform are aggregated under `infra/`.

## What to use

| Technology | Use it? | Where |
| --- | --- | --- |
| Terraform | **Yes** — every application | `infra/terraform/` |
| Docker | **Yes** — CI scanners and CodeBuild only | `infra/docker/` |
| Kubernetes | **No** for current COTS/VM apps | `infra/kubernetes/` (reserved) |

See [infra/README.md](infra/README.md) for the per-application evaluation.

## Layout

- `infra/terraform/modules/` — shared Terraform modules used by stacks
- `EC_TerraformModules/` — same modules plus EBS helpers, for the original module path
- `infra/terraform/stacks/` — one stack per application
- `infra/terraform/pipeline/` — CodePipeline/CodeBuild
- `infra/docker/` — CI scanner image and compose
- `infra/kubernetes/` — reserved; not a runtime for these apps
- `.github/workflows/` — DevSecOps PR gates

Required stack variables: `account_id`, `vpc_id` (or `networking.vpc_id`), instance lists, and `allowed_cidr_blocks` for admin networks.

## DevSecOps

Pull requests and `main` run `.github/workflows/ci-devsecops.yml`. CodePipeline plan jobs use `infra/terraform/pipeline/BuildSpecs/buildspec-plan.yaml`.

Local scan:

```bash
docker compose -f infra/docker/compose.yaml run --rm scan
```
