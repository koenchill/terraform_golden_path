#!/usr/bin/env python3
"""First-time apply of the platform stack, then migrate state into the new S3 backend.

Run from the repo root with AWS credentials that can create IAM, S3, and DynamoDB:

    python scripts/bootstrap_platform.py --yes
"""

from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PIPELINE = ROOT / "infra" / "terraform" / "pipeline"
PROVIDER = PIPELINE / "provider.tf"
S3_BACKEND = 'backend "s3" {}'
LOCAL_BACKEND = 'backend "local" {\n    path = "bootstrap.tfstate"\n  }'


def run(args: list[str], cwd: Path) -> None:
    print("+", " ".join(args), flush=True)
    subprocess.run(args, cwd=cwd, check=True)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--yes", action="store_true", help="apply without an extra prompt")
    parser.add_argument("--region", default="us-east-1")
    args = parser.parse_args()
    if not args.yes:
        sys.exit("Refusing to apply. Re-run with --yes after reviewing infra/terraform/DEPLOY.md.")

    original = PROVIDER.read_text(encoding="utf-8")
    if S3_BACKEND not in original:
        sys.exit(f"Expected {S3_BACKEND!r} in {PROVIDER}")
    PROVIDER.write_text(original.replace(S3_BACKEND, LOCAL_BACKEND, 1), encoding="utf-8")
    try:
        run(["terraform", "init", "-reconfigure", "-input=false"], PIPELINE)
        run(["terraform", "validate"], PIPELINE)
        run(["terraform", "apply", "-input=false", "-auto-approve"], PIPELINE)
        bucket = subprocess.check_output(
            ["terraform", "output", "-raw", "state_bucket_id"], cwd=PIPELINE, text=True
        ).strip()
        table = subprocess.check_output(
            ["terraform", "output", "-raw", "state_lock_table_name"], cwd=PIPELINE, text=True
        ).strip()
        role = subprocess.check_output(
            ["terraform", "output", "-raw", "github_actions_role_arn"], cwd=PIPELINE, text=True
        ).strip()
    finally:
        PROVIDER.write_text(original, encoding="utf-8")

    backend = PIPELINE / "backend.hcl"
    backend.write_text(
        "\n".join(
            [
                f'bucket         = "{bucket}"',
                'key            = "platform/terraform.tfstate"',
                f'region         = "{args.region}"',
                f'dynamodb_table = "{table}"',
                "encrypt        = true",
                "",
            ]
        ),
        encoding="utf-8",
    )
    run(
        [
            "terraform",
            "init",
            "-input=false",
            "-migrate-state",
            "-force-copy",
            f"-backend-config={backend.name}",
        ],
        PIPELINE,
    )
    print("Platform stack is in remote state.")
    print(f"Set GitHub variable AWS_ROLE_ARN={role}")
    print(f"Set GitHub variable TF_STATE_BUCKET={bucket}")
    print(f"Set GitHub variable TF_STATE_LOCK_TABLE={table}")
    print("Create the aws-terraform GitHub Environment with required reviewers.")


if __name__ == "__main__":
    main()
