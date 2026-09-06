#!/usr/bin/env python3
"""Print the remote-state object key for a Terraform root."""

from __future__ import annotations

import argparse
import re
import sys


def state_key(stack: str) -> str:
    path = stack.strip().replace("\\", "/").strip("/")
    if path in {"infra/terraform/pipeline", "pipeline"}:
        return "platform/terraform.tfstate"
    prefix = "infra/terraform/stacks/"
    if path.startswith(prefix):
        name = path[len(prefix) :]
    elif path.startswith("stacks/"):
        name = path[len("stacks/") :]
    else:
        name = path.split("/")[-1]
    name = re.sub(r"[^A-Za-z0-9._-]+", "-", name).strip("-")
    return f"stacks/{name}/terraform.tfstate"


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("stack")
    args = parser.parse_args()
    if not args.stack:
        sys.exit("stack path is required")
    print(state_key(args.stack))


if __name__ == "__main__":
    main()
