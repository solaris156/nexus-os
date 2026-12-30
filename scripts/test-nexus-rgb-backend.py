#!/usr/bin/env python3
"""Regression checks for the qualification-gated NEXUS RGB backend."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PKG = ROOT / "external/package/nexus-rgb"
DTS = ROOT / "external/board/anbernic/rg40xx-h/dts/allwinner/sun50i-h700-anbernic-rg40xx-h.dts"


def require(condition, message):
    if not condition:
        raise SystemExit("NEXUS RGB check failed: " + message)


def main():
    common = (PKG / "src/rgb_common.c").read_text()
    daemon = (PKG / "src/rgbd.c").read_text()
    init = (PKG / "src/S07nexus-rgb").read_text()
    mk = (PKG / "nexus-rgb.mk").read_text()
    dts = DTS.read_text()
    defconfig = (ROOT / "external/configs/nexus_rg40xx_h_defconfig").read_text()

    require("nexus,rgb-power-path-qualified" in common,
            "backend must require explicit Device Tree qualification")
    require("if (!rgb_power_path_qualified())" in common,
            "topology detection must fail closed without qualification")
    require("GPIO_V2_GET_LINE_IOCTL" in daemon and "H700_MCU_PWR" in daemon,
            "H700 GPIO backend was not preserved")
    require("serial@5001400" in daemon,
            "UART5 MCU discovery was not preserved")
    require('DAEMON=/usr/sbin/nexus-rgbd' in init and '"$DAEMON" --supported' in init,
            "init script must check hardware qualification before starting")
    require("nexus-rgbd" in mk and "nexus-rgbctl" in mk,
            "Buildroot package must build and install both tools")
    require("BR2_PACKAGE_NEXUS_RGB=y" in defconfig,
            "RGB backend must be compiled in the experimental image")
    require("gpio = <&pio 4 5 GPIO_ACTIVE_HIGH>" in dts and "/* PE5 */" in dts,
            "PE5 USB regulator assignment changed; re-audit before RGB activation")
    require("gpio = <&pio 8 7 GPIO_ACTIVE_HIGH>" in dts and "/* PI7 */" in dts,
            "PI7 USB VBUS assignment changed; re-audit before RGB activation")
    require("nexus,rgb-power-path-qualified" not in dts,
            "RG40XX-H must remain hardware-gated until electrical qualification")
    require("GPL-3.0+" in mk and (PKG / "src/LICENSE").is_file(),
            "GPL license metadata and full license text must be retained")
    print("NEXUS RGB: package integration and fail-closed hardware gate passed.")


if __name__ == "__main__":
    main()
