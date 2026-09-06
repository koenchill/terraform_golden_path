#!/usr/bin/env python3
"""Write a Terraform var-file from TF_VARS_JSON without printing secrets."""

from __future__ import annotations

import json
import os
import sys
from pathlib import Path


def payload_for_stack(raw: object, stack: str) -> dict:
    if not isinstance(raw, dict):
        raise SystemExit("TF_VARS_JSON must be a JSON object")
    if stack and stack in raw and isinstance(raw[stack], dict):
        return raw[stack]
    posix = stack.replace("\\", "/")
    if posix in raw and isinstance(raw[posix], dict):
        return raw[posix]
    name = posix.rsplit("/", 1)[-1]
    if name in raw and isinstance(raw[name], dict):
        return raw[name]
    nested_keys = {"account_id", "vpc_id", "aws_region", "allowed_cidr_blocks", "instances"}
    if any(key in raw for key in nested_keys):
        return raw
    raise SystemExit(f"TF_VARS_JSON has no object for stack {stack!r}")


def main() -> None:
    dest = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("apply.auto.tfvars.json")
    stack = os.environ.get("STACK_PATH", "")
    raw = os.environ.get("TF_VARS_JSON", "").strip()
    if not raw:
        sys.exit(0)
    payload = payload_for_stack(json.loads(raw), stack)
    dest.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    dest.chmod(0o600)
    print(f"Wrote var-file {dest}")


if __name__ == "__main__":
    main()
