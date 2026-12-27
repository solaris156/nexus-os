#!/usr/bin/env python3
"""Validate the NEXUS upstream source lock without network access."""
import json
import sys
from pathlib import Path

path = Path(__file__).resolve().parents[1] / "configs" / "upstream-lock.json"
data = json.loads(path.read_text(encoding="utf-8"))

errors = []
if data.get("schema_version") != 1:
    errors.append("schema_version must be 1")
if data.get("target", {}).get("device") != "Anbernic RG40XX H":
    errors.append("unexpected target device")
if data.get("target", {}).get("soc") != "Allwinner H700":
    errors.append("unexpected target SoC")

required_ids = {"batocera", "rocknix", "muos", "knulli", "minui", "stockmod"}
entries = {item.get("id"): item for item in data.get("upstream_firmware", [])}
missing = required_ids - entries.keys()
if missing:
    errors.append("missing upstream entries: " + ", ".join(sorted(missing)))

for item_id, item in entries.items():
    if not item.get("repository", "").startswith(("https://", "http://")):
        errors.append(f"{item_id}: repository URL missing")
    if not item.get("release"):
        errors.append(f"{item_id}: release snapshot missing")
    if not item.get("role"):
        errors.append(f"{item_id}: role missing")
    if not item.get("status"):
        errors.append(f"{item_id}: status missing")
    if item.get("status") == "reference-pinned" and not item.get("source_pins"):
        errors.append(f"{item_id}: pinned status requires source_pins")

for field in ("version_selection", "source_policy", "firmware_policy", "reproducibility"):
    if not data.get("policy", {}).get(field):
        errors.append(f"policy.{field} missing")

if errors:
    print("NEXUS upstream lock: FAILED")
    for error in errors:
        print(f" - {error}")
    sys.exit(1)

print(f"NEXUS upstream lock: OK ({len(entries)} upstream projects)")
print(f"Target: {data['target']['device']} / {data['target']['soc']}")
print(f"Audit date: {data['checked_at']}")
unpinned = [item.get("id") for item in entries.values() if not item.get("source_pins")]
if unpinned:
    print("Reference-only entries without immutable source pins: " + ", ".join(sorted(unpinned)))
print("Note: this is an offline metadata check, not a compatibility or release verification.")
