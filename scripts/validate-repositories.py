#!/usr/bin/env python3
"""Validate the NEXUS OS external repository catalog using only Python stdlib."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "configs" / "repositories.json"
MATRIX = ROOT / "configs" / "software-matrix.json"
ALLOWED_INTEGRATIONS = {
    "native_adapter",
    "source_build",
    "metadata_only",
    "reference_only",
    "manual_review",
}
REQUIRED_FIELDS = {"id", "name", "category", "url", "kind", "integration", "status", "compatibility", "notes"}
ID_PATTERN = re.compile(r"^[a-z0-9][a-z0-9-]*$")


def fail(message: str) -> None:
    print(f"repository catalog: ERROR: {message}", file=sys.stderr)
    raise SystemExit(1)


def main() -> None:
    try:
        data = json.loads(CATALOG.read_text(encoding="utf-8"))
    except FileNotFoundError:
        fail(f"missing {CATALOG.relative_to(ROOT)}")
    except json.JSONDecodeError as exc:
        fail(f"invalid JSON at line {exc.lineno}, column {exc.colno}: {exc.msg}")

    if data.get("schema_version") != 1:
        fail("schema_version must be 1")
    if not isinstance(data.get("repositories"), list) or not data["repositories"]:
        fail("repositories must be a non-empty array")

    seen: set[str] = set()
    for index, repo in enumerate(data["repositories"]):
        label = f"repositories[{index}]"
        if not isinstance(repo, dict):
            fail(f"{label} must be an object")
        missing = REQUIRED_FIELDS - repo.keys()
        if missing:
            fail(f"{label} is missing fields: {', '.join(sorted(missing))}")

        repo_id = repo["id"]
        if not isinstance(repo_id, str) or not ID_PATTERN.fullmatch(repo_id):
            fail(f"{label}.id must be lowercase kebab-case")
        if repo_id in seen:
            fail(f"duplicate repository id: {repo_id}")
        seen.add(repo_id)

        if repo["integration"] not in ALLOWED_INTEGRATIONS:
            fail(f"{label}.integration is not supported")
        if repo["status"] not in {"candidate", "enabled", "disabled", "blocked"}:
            fail(f"{label}.status is not supported")
        if not isinstance(repo["category"], list) or not repo["category"]:
            fail(f"{label}.category must be a non-empty array")
        if not isinstance(repo["compatibility"], list) or not repo["compatibility"]:
            fail(f"{label}.compatibility must be a non-empty array")

        for field in ("url", "website"):
            value = repo.get(field)
            if value is None:
                continue
            parsed = urlparse(value)
            if parsed.scheme != "https" or not parsed.netloc:
                fail(f"{label}.{field} must be an absolute HTTPS URL")

    policy = data.get("security_policy", {})
    if policy.get("allow_http") is not False:
        fail("security_policy.allow_http must be false")
    if policy.get("require_sha256_for_downloaded_artifacts") is not True:
        fail("SHA-256 verification must be required")
    if policy.get("install_external_apps_outside_base_rootfs") is not True:
        fail("external applications must be installed outside the base rootfs")

    try:
        matrix = json.loads(MATRIX.read_text(encoding="utf-8"))
    except FileNotFoundError:
        fail(f"missing {MATRIX.relative_to(ROOT)}")
    except json.JSONDecodeError as exc:
        fail(f"invalid software matrix JSON at line {exc.lineno}, column {exc.colno}: {exc.msg}")

    if matrix.get("schema_version") != 1:
        fail("software matrix schema_version must be 1")
    software = matrix.get("software")
    if not isinstance(software, list) or not software:
        fail("software matrix must contain a non-empty software array")
    source_ids = seen
    software_ids: set[str] = set()
    allowed_statuses = {"included", "experimental", "candidate", "planned", "host_only", "reference_only", "blocked"}
    for index, item in enumerate(software):
        label = f"software[{index}]"
        if not isinstance(item, dict):
            fail(f"{label} must be an object")
        for field in ("id", "name", "category", "source_id", "delivery", "device_status", "notes"):
            if not isinstance(item.get(field), str) or not item[field]:
                fail(f"{label}.{field} must be a non-empty string")
        if not ID_PATTERN.fullmatch(item["id"]):
            fail(f"{label}.id must be lowercase kebab-case")
        if item["id"] in software_ids:
            fail(f"duplicate software id: {item['id']}")
        software_ids.add(item["id"])
        if item["source_id"] not in source_ids:
            fail(f"{label}.source_id does not exist in repositories.json: {item['source_id']}")
        if item["device_status"] not in allowed_statuses:
            fail(f"{label}.device_status is not supported")

    print(
        f"repository catalog: OK ({len(seen)} sources); "
        f"software matrix: OK ({len(software_ids)} entries)"
    )


if __name__ == "__main__":
    main()
