#!/usr/bin/env python3
"""Validate the NEXUS OS RG40XX H emulator candidate catalogue."""
import json
from pathlib import Path

path = Path("configs/emulator-catalog.json")
catalog = json.loads(path.read_text(encoding="utf-8"))

assert catalog.get("schema_version") == 1
assert catalog.get("device") == "Anbernic RG40XX H"
assert catalog.get("memory_mb") == 1024
systems = catalog.get("systems")
assert isinstance(systems, list) and len(systems) >= 30

names = [item.get("system") for item in systems]
assert all(isinstance(name, str) and name.strip() for name in names)
assert len(names) == len(set(names)), "duplicate system names"

for item in systems:
    assert item.get("tier") in {"A", "B", "C"}, item
    assert isinstance(item.get("candidates"), list) and item["candidates"], item
    assert isinstance(item.get("cores", []), list), item
    assert isinstance(item.get("standalone", []), list), item

by_name = {item["system"]: item for item in systems}
assert by_name["GameCube / Wii"]["tier"] == "C"
assert by_name["PlayStation 2"]["tier"] == "C"
assert by_name["Nintendo 64"]["tier"] == "B"
assert by_name["PlayStation"]["tier"] == "A"

print(f"OK: {len(systems)} emulator/system groups; tiers A/B/C and candidate metadata valid.")
