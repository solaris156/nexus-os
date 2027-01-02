#!/usr/bin/env python3
"""Generate the RG40XX H panel firmware inside an extracted Linux source tree."""

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PANEL_SOURCE = ROOT / "external/package/nexus-panel-firmware/src"
sys.path.insert(0, str(PANEL_SOURCE))
import make_panel_h700  # noqa: E402


def main():
    if len(sys.argv) != 2:
        raise SystemExit("Usage: install-kernel-panel-firmware.py <linux-source-dir>")

    kernel = Path(sys.argv[1]).resolve()
    if not (kernel / "Makefile").is_file():
        raise SystemExit(f"Not a Linux source tree: {kernel}")

    destination = kernel / "firmware/panels"
    destination.mkdir(parents=True, exist_ok=True)

    for filename in (
        "anbernic,rg40xx-panel.json",
        "anbernic,rg40xx-v2-panel.json",
    ):
        description = json.loads((PANEL_SOURCE / "panels" / filename).read_text(encoding="utf-8"))
        output = destination / description["file"]
        output.write_bytes(make_panel_h700.panel_bytes(description))
        print(f"Installed built-in kernel firmware: {output}")


if __name__ == "__main__":
    main()
