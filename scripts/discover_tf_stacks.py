#!/usr/bin/env python3
"""Print JSON list of Terraform roots for GitHub Actions matrix jobs."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TF = ROOT / "infra" / "terraform"


def main() -> None:
    stacks: list[str] = []
    stacks_dir = TF / "stacks"
    if stacks_dir.is_dir():
        for path in sorted(stacks_dir.iterdir()):
            if path.is_dir() and any(path.glob("*.tf")):
                stacks.append(path.relative_to(ROOT).as_posix())
    pipeline = TF / "pipeline"
    if pipeline.is_dir() and any(pipeline.glob("*.tf")):
        stacks.append(pipeline.relative_to(ROOT).as_posix())
    print(json.dumps(stacks))


if __name__ == "__main__":
    main()
