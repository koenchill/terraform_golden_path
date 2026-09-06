#!/usr/bin/env python3
"""Fail the build when Terraform violates selected OWASP Top 10 IaC controls."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SKIP_DIR_NAMES = {".git", ".terraform", ".github"}

# Admin and data stores must never be world-open (A01 Broken Access Control, A05 Misconfiguration).
RESTRICTED_PORTS = {22, 3389, 1433, 1521, 1522, 2484, 3306, 5432, 445, 25, 139, 135, 5985, 5986, 27017}

SECRET_PATTERNS = [
    (re.compile(r'access_key\s*=\s*"(?!\$\{)(?!"").+"', re.I), "A07 hardcoded AWS access key"),
    (re.compile(r'secret_key\s*=\s*"(?!\$\{)(?!"").+"', re.I), "A07 hardcoded AWS secret key"),
    (re.compile(r'AKIA[0-9A-Z]{16}'), "A07 AWS access key id"),
    (re.compile(r'DB_PASSWORD\s*=\s*"(password|welcome1|admin|changeme)"', re.I), "A02 hardcoded database password"),
]

SANITIZER_MARKERS = [
    "OWASP A01/A05",
    "public_web_ports",
    "allowed_cidr_blocks",
]


def iter_tf_files() -> list[Path]:
    files: list[Path] = []
    for path in ROOT.rglob("*.tf"):
        if any(part in SKIP_DIR_NAMES for part in path.parts):
            continue
        files.append(path)
    return files


def check_sanitizer_present() -> list[str]:
    sg = ROOT / "infra" / "terraform" / "modules" / "SecurityGroup" / "security_group.tf"
    text = sg.read_text(encoding="utf-8") if sg.exists() else ""
    missing = [marker for marker in SANITIZER_MARKERS if marker not in text]
    if missing or not sg.exists():
        return [
            "A01/A05: SecurityGroup module is missing the internet-exposure sanitizer "
            f"({', '.join(missing) or 'file missing'})"
        ]
    return []


def check_restricted_ports(path: Path, text: str) -> list[str]:
    findings: list[str] = []
    if path.as_posix().endswith("infra/terraform/modules/SecurityGroup/security_group.tf") or path.as_posix().endswith("EC_TerraformModules/SecurityGroup/security_group.tf"):
        return findings

    blocks = re.split(r"\n\s*\{", text)
    for block in blocks:
        if "0.0.0.0/0" not in block and "::/0" not in block:
            continue
        ports = [int(p) for p in re.findall(r"(?:from_port|to_port)\s*=\s*(\d+)", block)]
        if any(port in RESTRICTED_PORTS for port in ports):
            findings.append(
                f"{path}: A01/A05 world-open restricted port {sorted(set(ports) & RESTRICTED_PORTS)}"
            )
    return findings


def check_secrets(path: Path, text: str) -> list[str]:
    findings: list[str] = []
    for pattern, label in SECRET_PATTERNS:
        if pattern.search(text):
            findings.append(f"{path}: {label}")
    return findings


def main() -> int:
    findings: list[str] = []
    findings.extend(check_sanitizer_present())

    for path in iter_tf_files():
        try:
            text = path.read_text(encoding="utf-8", errors="replace")
        except OSError:
            continue
        findings.extend(check_restricted_ports(path, text))
        findings.extend(check_secrets(path, text))

    if findings:
        print("OWASP IaC controls failed:")
        for item in findings:
            print(f"  - {item}")
        return 1

    print("OWASP IaC controls passed (A01, A02, A05, A07).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
