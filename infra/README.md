# Infrastructure

Docker, Kubernetes, and Terraform live together here. Adoption is by need, not by default.

| Technology | Role in this repo | Adopt now? |
| --- | --- | --- |
| **Terraform** | Source of truth for every application stack | **Yes** — already in use |
| **Docker** | Reproducible DevSecOps scanners | **Yes — CI only** |
| **Kubernetes** | Application runtime (EKS/pods) | **No** for current COTS/VM apps |

GitHub is the application repository. GitHub Actions is the plan/apply runner. AWS CodeCommit and CodePipeline stay in `infra/terraform/pipeline/Modules/` only as an optional drain path.

## Per application

| Application | Terraform | Docker runtime | Kubernetes |
| --- | --- | --- | --- |
| Archer | Required (web/services/DB EC2) | No | No |
| Broadcom DLP | Required (Enforce EC2 + RDS) | No | No |
| DBProtect | Required (console EC2) | No | No |
| IRT Portal | Required (EC2, ENIs, SSM) | No | No |
| SO_App | Required (EC2 today) | Only if rewritten as a 12-factor app | Only after a rewrite |
| SharedServices | Required (AMI + SGs) | No (AMIs, not container images) | No |
| Tenable Security Center | Required (EC2) | No | No |
| Tenable Nessus + AMI | Required (EC2 + AMI capture) | No | No |
| Platform pipeline | Required (OIDC role + state bucket) | CI scanner image only | No |

Vendor products (Archer, Broadcom DLP, DBProtect, Tenable) are licensed VM appliances. Extra ENIs, RDP/SMB/Oracle ports, DLM snapshots, and AMI-from-instance are VM lifecycle tools. An EKS cluster would sit beside those VMs and would not replace them.

## Layout

```
infra/
  terraform/     # stacks, modules, GitHub OIDC platform stack
  docker/        # CI scanner image and local compose
  kubernetes/    # reserved; no cluster for current apps
```

Run Terraform from `infra/terraform/stacks/<app>`. First AWS apply is documented in [terraform/DEPLOY.md](terraform/DEPLOY.md). Run local security scans with `docker compose -f infra/docker/compose.yaml run --rm scan`.
