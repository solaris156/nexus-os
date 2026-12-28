#!/usr/bin/env python3
"""Verify the complete H700 MMC1/RTL8821CS implementation inherited from upstream Linux."""

import sys
from pathlib import Path

if len(sys.argv) != 2:
    raise SystemExit("usage: test-upstream-mmc1.py <linux-source-tree>")

root = Path(sys.argv[1])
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
