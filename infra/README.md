# Infrastructure

Docker, Kubernetes, and Terraform live together here. Adoption is by need, not by default.

| Technology | Role in this repo | Adopt now? |
| --- | --- | --- |
| **Terraform** | Source of truth for every application stack | **Yes** — already in use |
| **Docker** | Reproducible DevSecOps scanners and CodeBuild images | **Yes — CI only** |
| **Kubernetes** | Application runtime (EKS/pods) | **No** for current COTS/VM apps |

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
| InfoEliteSec Pipeline | Required (CodePipeline/CodeBuild) | Yes — CodeBuild `LINUX_CONTAINER` | No |

Vendor products (Archer, Broadcom DLP, DBProtect, Tenable) are licensed VM appliances. Extra ENIs, RDP/SMB/Oracle ports, DLM snapshots, and AMI-from-instance are VM lifecycle tools. An EKS cluster would sit beside those VMs and would not replace them.

## Layout

```
infra/
  terraform/     # stacks, modules, pipeline
  docker/        # CI scanner image and local compose
  kubernetes/    # reserved; no cluster for current apps

EC_TerraformModules/  # same modules plus EBS helpers (legacy path)
```

Run Terraform from `infra/terraform/stacks/<app>`. Run local security scans with `docker compose -f infra/docker/compose.yaml run --rm scan`.
