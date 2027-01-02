#!/usr/bin/env python3
"""Verify the complete H700 MMC1/RTL8821CS implementation inherited from upstream Linux."""

import sys
from pathlib import Path

if len(sys.argv) != 2:
    raise SystemExit("usage: test-upstream-mmc1.py <linux-source-tree>")

root = Path(sys.argv[1])
repo = Path(__file__).resolve().parents[1]
board_dts = repo / "external/board/anbernic/rg40xx-h/dts/allwinner/sun50i-h700-anbernic-rg40xx-h.dts"
if '#include "allwinner/sun50i-h700-anbernic-rg35xx-plus.dts"' not in board_dts.read_text(encoding="utf-8"):
    raise SystemExit("NEXUS RG40XX H DTS must include the upstream RG35XX Plus base from the allwinner/ subdirectory")
original_patch = repo / "external/board/anbernic/rg40xx-h/linux-patches/upstream-original/009-0127-enable-mmc1-for-RG35XX-2024.patch"
active_patch = repo / "external/board/anbernic/rg40xx-h/linux-patches/upstream/009-0127-enable-mmc1-for-RG35XX-2024.patch"
if not original_patch.is_file() or active_patch.exists():
    raise SystemExit("keep the complete original MMC1 patch for provenance, but do not reapply it to Linux 7.3.5")
plus = root / "arch/arm64/boot/dts/allwinner/sun50i-h700-anbernic-rg35xx-plus.dts"
if not plus.is_file():
    raise SystemExit(f"missing upstream H700 base DTS: {plus}")

text = plus.read_text(encoding="utf-8")
start = text.find("&mmc1 {")
if start < 0:
    raise SystemExit("upstream RG35XX Plus DTS has no complete &mmc1 node")
end = text.find("\n};", start)
if end < 0:
    raise SystemExit("upstream &mmc1 node is not closed")
node = text[start:end]

required = (
    "vmmc-supply = <&reg_cldo4>;",
    "vqmmc-supply = <&reg_aldo4>;",
    "mmc-pwrseq = <&wifi_pwrseq>;",
    "bus-width = <4>;",
    "non-removable;",
    'status = "okay";',
    "sdio_wifi: wifi@1 {",
    "interrupts = <6 15 IRQ_TYPE_LEVEL_LOW>;",
)
missing = [item for item in required if item not in node]
if missing:
    raise SystemExit("upstream MMC1/Wi-Fi component is incomplete: " + ", ".join(missing))

print("Upstream Linux H700 MMC1 + RTL8821CS component is complete and inherited by the NEXUS RG40XX H DTS.")
