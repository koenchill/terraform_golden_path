# Docker

Used for **CI and local scanning only**. Application runtimes stay on EC2.

CodeBuild already uses `aws/codebuild/standard:5.0` (`LINUX_CONTAINER`). The image in `ci-scanner/` pins Terraform, Checkov, Trivy, and Gitleaks so those same gates can run locally.

```bash
docker compose -f infra/docker/compose.yaml run --rm scan
```

Do not add per-app Dockerfiles for Archer, Broadcom DLP, DBProtect, Tenable, or IRT Portal. Those products are not vendor-supported as containers.
