#!/usr/bin/env python3
"""Validate the pinned libretro core catalog and existing NEXUS recipes."""
from __future__ import annotations
import csv
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TABLE = ROOT / "external/package/nexus-libretro-cores/cores.tsv"
PKGROOT = ROOT / "external/package"
VALID_TYPES = {"make", "cmake", "git-make", "git-cmake"}
HEX_COMMIT = re.compile(r"^[0-9a-f]{40}$")
TAG = re.compile(r"^v?[0-9]+(?:\\.[0-9A-Za-z_-]+)+$")
NAME = re.compile(r"^[a-z0-9][a-z0-9-]*$")


def main() -> int:
    errors: list[str] = []
    with TABLE.open(encoding="utf-8", newline="") as stream:
        lines = (line for line in stream if line.strip() and not line.lstrip().startswith("#"))
        rows = list(csv.reader(lines, delimiter="\\t"))
    if not rows:
        errors.append("catalog is empty")
    names: set[str] = set()
    for number, row in enumerate(rows, start=2):
        if len(row) != 10:
            errors.append(f"line {number}: expected 10 columns, got {len(row)}")
            continue
        name, repo, version, so, subdir, makefile, options, kind, system, default = row
        if not NAME.fullmatch(name):
            errors.append(f"line {number}: invalid core name {name!r}")
        if name in names:
            errors.append(f"line {number}: duplicate core name {name}")
        names.add(name)
        if not re.fullmatch(r"[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+", repo):
            errors.append(f"line {number}: invalid GitHub repository {repo!r}")
        if not (HEX_COMMIT.fullmatch(version) or TAG.fullmatch(version)):
            errors.append(f"line {number}: version is not a pinned commit or tag: {version!r}")
        if kind not in VALID_TYPES:
            errors.append(f"line {number}: unsupported build type {kind!r}")
        if default not in {"y", "n"}:
            errors.append(f"line {number}: default must be y or n")
        if not so or not makefile or not subdir or not system:
            errors.append(f"line {number}: required field is empty")
        recipe = PKGROOT / f"nexus-libretro-{name}" / f"nexus-libretro-{name}.mk"
        if recipe.exists():
            text = recipe.read_text(encoding="utf-8")
            match = re.search(r"^NEXUS_LIBRETRO_[A-Z0-9_]+_VERSION\\s*=\\s*(\\S+)", text, re.M)
            if not match:
                errors.append(f"{recipe.relative_to(ROOT)}: missing pinned VERSION")
            elif match.group(1) != version:
                errors.append(f"{recipe.relative_to(ROOT)}: recipe version {match.group(1)} != catalog {version}")
    if len(rows) != 40:
        errors.append(f"expected 40 imported core entries, found {len(rows)}")
    if errors:
        print("Libretro catalog validation FAILED:")
        for error in errors:
            print(f"  - {error}")
        return 1
    print(f"Libretro catalog OK: {len(rows)} unique cores; existing recipes match pinned versions.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
