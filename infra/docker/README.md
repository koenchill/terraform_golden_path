# Docker

Used for **CI and local scanning only**. Application runtimes stay on EC2.

The image in `ci-scanner/` pins Terraform, Checkov, Trivy, and Gitleaks so the same gates as `.github/workflows/ci-devsecops.yml` can run locally.

```bash
docker compose -f infra/docker/compose.yaml run --rm scan
```

Do not add per-app Dockerfiles for Archer, Broadcom DLP, DBProtect, Tenable, or IRT Portal. Those products are not vendor-supported as containers.
