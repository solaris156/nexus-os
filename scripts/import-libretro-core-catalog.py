#!/usr/bin/env python3
"""Validate and export the pinned libretro core catalog imported from RG40XXH-OS."""
import csv
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TSV = ROOT / "external/package/nexus-libretro-cores/cores.tsv"
OUT = ROOT / "configs/libretro-core-candidates.json"
EXPECTED = {"nazwa", "repo", "commit", "plik_so", "katalog", "makefile", "opcje_make", "typ", "system", "domyslnie"}
METHODS = {"make", "cmake", "git-make", "git-cmake"}
NAME = re.compile(r"^[a-z0-9][a-z0-9-]*$")
REPO = re.compile(r"^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$")
COMMIT = re.compile(r"^(?:[0-9a-f]{40}|v[0-9][A-Za-z0-9._-]*)$")

def load():
    with TSV.open(encoding="utf-8", newline="") as stream:
        header = stream.readline().lstrip("# ").rstrip("\n")
        reader = csv.DictReader([header, *stream], delimiter="\t")
        if set(reader.fieldnames or []) != EXPECTED:
            raise ValueError("Unexpected TSV header")
        rows = list(reader)
    if len(rows) < 30:
        raise ValueError(f"Expected at least 30 pinned cores, found {len(rows)}")
    seen = set()
    result = []
    for row in rows:
        name = row["nazwa"]
        if not NAME.fullmatch(name) or name in seen:
            raise ValueError(f"Invalid or duplicate core id: {name}")
        seen.add(name)
        if not REPO.fullmatch(row["repo"]):
            raise ValueError(f"Invalid repository for {name}: {row['repo']}")
        if not COMMIT.fullmatch(row["commit"]):
            raise ValueError(f"Invalid pin for {name}: {row['commit']}")
        if row["typ"] not in METHODS:
            raise ValueError(f"Unsupported build method for {name}: {row['typ']}")
        if row["domyslnie"] not in {"y", "n"}:
            raise ValueError(f"Invalid default flag for {name}")
        if not row["plik_so"] or not row["system"]:
            raise ValueError(f"Missing library/system metadata for {name}")
        result.append({
            "id": name,
            "package": "nexus-libretro-" + name,
            "repository": row["repo"],
            "pin": row["commit"],
            "library_file": row["plik_so"] + "_libretro.so",
            "source_subdirectory": row["katalog"],
            "makefile": row["makefile"],
            "make_options": row["opcje_make"],
            "build_method": row["typ"],
            "systems": row["system"],
            "recommended_default": row["domyslnie"] == "y",
            "integration_status": ("existing-nexus-recipe" if name in {"fceumm", "gambatte", "mgba"} else "buildroot-pass" if name in {"nestopia", "quicknes", "fuse"} else "catalogued-not-yet-integrated")
        })
    return {"schema_version": 1, "source_repository": "solaris156/rg40xxh-os", "source_commit": "275d4f47055dbaf9b6eb7db4987818f11a76f1e7", "core_count": len(result), "cores": result}

def main():
    data = load()
    rendered = json.dumps(data, ensure_ascii=False, indent=2) + "\n"
    if "--check" in sys.argv:
        if not OUT.exists() or OUT.read_text(encoding="utf-8") != rendered:
            raise SystemExit("libretro core catalog is stale; run scripts/import-libretro-core-catalog.py")
        print(f"PASS: {data['core_count']} pinned libretro core entries")
    else:
        OUT.parent.mkdir(parents=True, exist_ok=True)
        OUT.write_text(rendered, encoding="utf-8")
        print(f"Wrote {data['core_count']} pinned libretro core entries to {OUT.relative_to(ROOT)}")

if __name__ == "__main__":
    main()
