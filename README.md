# terraform_golden_path

Shared Terraform modules and application stacks for InfoSec workloads.

## Layout

- `TerraformModules/` — reusable modules (EC2, security groups, DLM, Lambda start/stop, RDS, Secrets Manager, AMI, SSM, S3)
- `EC_*` — one stack per application
- `EC_InfoEliteSec-Pipeline/` — CodePipeline/CodeBuild that plans and applies each app

## Application stacks

| Stack | Purpose |
| --- | --- |
| `EC_Archer` | Archer web, services, and database instances |
| `EC_Broadcom` | Broadcom DLP Enforce + RDS |
| `EC_DBProtect` | DBProtect console |
| `EC_IRTPortal` | IRT Portal instances, ENIs, and DLM scripts |
| `EC_SO_App` | Shared/org application instances |
| `EC_SharedServices` | Golden AMIs and shared security groups |
| `EC_Tenable Nessus Sc` | Tenable Security Center |
| `EC_Tenable Nessus-With-AMI` | Tenable Nessus plus AMI capture |

Each stack uses a partial S3 backend. Supply backend config and tfvars at plan/apply time.

Required variables for most stacks: `account_id`, `vpc_id` (or `networking.vpc_id`), and instance lists.
Set `allowed_cidr_blocks` (or `allowed_ssh_cidrs` in Shared Services) to your VPN or admin networks. Non-web ports are not left open to `0.0.0.0/0`.

## DevSecOps

Pull requests and `main` run `.github/workflows/ci-devsecops.yml`. AWS CodePipeline plan jobs run the same classes of control in `EC_InfoEliteSec-Pipeline/BuildSpecs/buildspec-plan.yaml`.

| Control | Tool | OWASP mapping |
| --- | --- | --- |
| SAST | Checkov, Trivy config, `terraform validate` | A01, A04, A05 |
| SCA | Trivy filesystem, Dependabot | A06 |
| Secrets | Gitleaks | A02, A07 |
| IaC guardrails | `scripts/owasp_iac_checks.py` plus Security Group sanitizer | A01, A02, A05, A07 |
| DAST | OWASP ZAP baseline | A03, A05, A10 |

DAST runs from `.github/workflows/dast.yml` (manual or Monday schedule) when you set repository variable `DAST_TARGET_URL` or pass a target URL to workflow dispatch.
