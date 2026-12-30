#!/usr/bin/env python3
"""Static regression checks for the RG40XX H LCD panel integration."""

import json
import re
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BOARD = ROOT / "external/board/anbernic/rg40xx-h"
PKG = ROOT / "external/package/nexus-panel-firmware"
GENERATOR = PKG / "src/make_panel_h700.py"
INSTALLER = ROOT / "scripts/install-kernel-panel-firmware.py"

PANELS = {
    "original": {
        "json": "anbernic,rg40xx-panel.json",
        "compatible": 'compatible = "anbernic,rg40xx-panel", "panel-mipi-dpi-spi";',
        "waits": (1, 10, 120, 0),
        "bus_flags": 10,
        "timings": 2,
        "first_command": bytes((2, 0xFF, 0x30, 2, 0xFF, 0x52)),
    },
    "v2": {
        "json": "anbernic,rg40xx-v2-panel.json",
        "compatible": 'compatible = "anbernic,rg40xx-v2-panel", "panel-mipi-dpi-spi";',
        "waits": (5, 20, 120, 0),
        "bus_flags": 70,
        "timings": 1,
        "first_command": bytes((4, 0xD7, 0x61, 0x74, 0x97)),
    },
}


def fail(message):
    raise SystemExit("RG40XX H panel test failed: " + message)


def check_patch_hunk_counts(path):
    lines = path.read_text(encoding="utf-8").splitlines()
    hunk = None
    old_count = new_count = 0

    def finish():
        if hunk is not None and (old_count != hunk[1] or new_count != hunk[2]):
            fail(
                f"malformed patch hunk at line {hunk[0]}: "
                f"expected {hunk[1]}/{hunk[2]}, got {old_count}/{new_count}"
            )

    for number, line in enumerate(lines, 1):
        match = re.match(r"^@@ -\d+(?:,(\d+))? \+\d+(?:,(\d+))? @@", line)
        if match:
            finish()
            hunk = (number, int(match.group(1) or 1), int(match.group(2) or 1))
            old_count = new_count = 0
            continue
        if hunk is None:
            continue
        if line.startswith("diff --git ") or line.startswith("From ") or line == "-- ":
            finish()
            hunk = None
        elif line.startswith(" "):
            old_count += 1
            new_count += 1
        elif line.startswith("-") and not line.startswith("---"):
            old_count += 1
        elif line.startswith("+") and not line.startswith("+++"):
            new_count += 1
        elif line.startswith(chr(92)):
            continue

    finish()


def main():
    if not GENERATOR.is_file():
        fail("missing panel firmware generator")
    check_patch_hunk_counts(BOARD / "linux-patches/0002-rg35xx-enable-HDMI-LCD.patch")

    for variant, expected in PANELS.items():
        desc_path = PKG / "src/panels" / expected["json"]
        desc = json.loads(desc_path.read_text(encoding="utf-8"))
        if desc.get("file") != expected["json"].replace(".json", ".panel"):
            fail(f"{variant}: firmware filename does not match the description")

        with tempfile.TemporaryDirectory(prefix="nexus-panel-test-") as tmp:
            output = Path(tmp) / desc["file"]
            subprocess.run(
                [sys.executable, "-I", str(GENERATOR), str(desc_path), str(output)],
                check=True,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
            )
            blob = output.read_bytes()

        if blob[:16] != b"PANEL-FIRMWARE\x00\x01":
            fail(f"{variant}: invalid firmware magic or version")
        if len(blob) < 96:
            fail(f"{variant}: firmware table is unexpectedly short")

        config = struct.unpack_from(">HHH2s8sHHHH8sHHII2sBB", blob, 16)
        width, height, rotation = config[:3]
        waits = config[5:9]
        bus_flags = config[13]
        timing_count = config[16]

        if (width, height, rotation) != (81, 61, 0):
            fail(f"{variant}: unexpected physical panel dimensions")
        if tuple(waits) != expected["waits"]:
            fail(f"{variant}: reset/init/sleep/backlight delays differ")
        if bus_flags != expected["bus_flags"]:
            fail(f"{variant}: bus flags differ")
        if timing_count != expected["timings"]:
            fail(f"{variant}: unexpected timing count")

        timing = struct.unpack_from(">8HII", blob, 64)
        if timing[:8] != (640, 64, 4, 42, 480, 100, 4, 16):
            fail(f"{variant}: unexpected 640x480 porch timing")
        if timing[8] != 27000:
            fail(f"{variant}: preferred clock is not 27 MHz")

        command_offset = 64 + timing_count * 32
        if not blob[command_offset:].startswith(expected["first_command"]):
            fail(f"{variant}: panel initialization sequence differs")

        dts_path = BOARD / "dts-overlay/allwinner" / (
            "sun50i-h700-anbernic-rg40xx-h.dts"
            if variant == "original"
            else "sun50i-h700-anbernic-rg40xx-h-v2-panel.dts"
        )
        dts = dts_path.read_text(encoding="utf-8")
        if expected["compatible"] not in dts:
            fail(f"{variant}: Device Tree compatible does not select its firmware")

    with tempfile.TemporaryDirectory(prefix="nexus-kernel-firmware-") as tmp:
        kernel_tree = Path(tmp)
        (kernel_tree / "Makefile").write_text("# test Linux tree\\n")
        subprocess.run(
            [sys.executable, "-I", str(INSTALLER), str(kernel_tree)],
            check=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
        )
        for expected in PANELS.values():
            generated = kernel_tree / "firmware/panels" / expected["json"].replace(".json", ".panel")
            if not generated.is_file() or generated.stat().st_size < 96:
                fail("kernel firmware installer did not create both panel tables")

    kernel_config = (BOARD / "linux-sun50i-h700.config").read_text()
    if 'CONFIG_EXTRA_FIRMWARE="panels/anbernic,rg40xx-panel.panel panels/anbernic,rg40xx-v2-panel.panel"' not in kernel_config:
        fail("panel firmware is not embedded into the kernel")
    if 'CONFIG_EXTRA_FIRMWARE_DIR="firmware"' not in kernel_config:
        fail("kernel firmware directory is not configured")
    if "CONFIG_JOYSTICK_ROCKNIX_SINGLEADC=y" not in kernel_config:
        fail("ROCKNIX single-ADC joystick driver is not enabled")

    build_script = (ROOT / "scripts/build-rootfs.sh").read_text()
    if not ("linux-extract" in build_script and "install-kernel-panel-firmware.py" in build_script and "linux-reconfigure" in build_script):
        fail("build script does not stage firmware before kernel configuration")
    if not (build_script.index("linux-extract") < build_script.index("install-kernel-panel-firmware.py") < build_script.index("linux-reconfigure") < build_script.index('-j"$JOBS"')):
        fail("kernel firmware staging is not ordered between extraction and the full build")

    rocknix_dts = (BOARD / "dts/upstream-rocknix-1to1/sun50i-h700-anbernic-rg40xx-h.dts").read_text()
    if '#include "../allwinner/sun50i-h700-anbernic-rg35xx-plus.dts"' not in rocknix_dts:
        fail("ROCKNIX 1:1 RG40XX H DTS must resolve the upstream RG35XX Plus base from the sibling allwinner directory")

    base_dts = (BOARD / "dts-overlay/allwinner/sun50i-h700-anbernic-rg40xx-h.dts").read_text()
    if '&pio {' not in base_dts or 'uart5_ph_pins: uart5-ph-pins' not in base_dts:
        fail("RG40XX H board DTS must define the UART5 PH2/PH3 pin group under &pio")
    if 'pins = "PH2", "PH3";' not in base_dts or 'function = "uart5";' not in base_dts:
        fail("RG40XX H board DTS UART5 pin group must use PH2/PH3 with the uart5 function")
    if 'pinctrl-0 = <&uart5_ph_pins>;' not in base_dts or 'status = "okay";' not in base_dts:
        fail("RG40XX H board DTS must enable UART5 with its board-local pin group")
    for token in (
        "mmc0 = &mmc0;",
        "mmc1 = &mmc2;",
        "mmc2 = &mmc1;",
        "stick-range = <2766>;",
        "stick-deadzone = <45>;",
        '&hdmi {',
        '&{/connector} {',
        "&ahub1_mach_hdmi {",
        "regulator-min-microvolt = <900000>;",
        "regulator-max-microvolt = <960000>;",
        'rocknix-dt-id = "sun50i-h700-anbernic-rg40xx-h";',
    ):
        if token not in base_dts:
            fail(f"RG40XX H Device Tree is missing {token}")

    sd2_patch = (ROOT / "external/board/anbernic/rg40xx-h/linux-patches/upstream/008-0126-20241018_macroalpha82_rg35xx_add_additional_hardware_support.patch").read_text()
    sd2_power_patch = (ROOT / "external/board/anbernic/rg40xx-h/linux-patches/upstream/023-0159-arm64-dts-rg35xx-2024-keep-the-second-sd-card-powered.patch").read_text()
    if "reg_vcc3v3_mmc2" not in sd2_patch or "+&mmc2 {" not in sd2_patch or "regulator-always-on;" not in sd2_power_patch:
        fail("upstream second SD slot patches are incomplete")
    if '#include "sun50i-h700-pp-sd2.dtsi"' in (BOARD / "dts-overlay/allwinner/sun50i-h700-anbernic-rg40xx-h.dts").read_text():
        fail("duplicate second-SD nodes would be defined in the final Device Tree")

    gpu_patch = (ROOT / "external/board/anbernic/rg40xx-h/linux-patches/upstream/001-0007-rg35xx-add-GPU-opp.patch").read_text()
    if "opp-648000000" not in gpu_patch or "opp-696000000" in gpu_patch:
        fail("Batocera H700 GPU OPP patch must stop at 648 MHz")
    board_dts = (BOARD / "dts-overlay/allwinner/sun50i-h700-anbernic-rg40xx-h.dts").read_text()
    if '#include "sun50i-h700-pp-gpu-opp.dtsi"' in board_dts:
        fail("duplicate GPU OPP include would redefine gpu_opp_table")
    if "regulator-min-microvolt = <900000>;" not in board_dts or "regulator-max-microvolt = <960000>;" not in board_dts:
        fail("GPU regulator range does not cover the selected OPP table")

    defconfig = (ROOT / "external/configs/nexus_rg40xx_h_defconfig").read_text()
    if "BR2_PACKAGE_NEXUS_AB_BOOT_FILES=y" not in defconfig:
        fail("per-slot kernel/DTB staging package is not enabled")
    local_de33 = "$(BR2_EXTERNAL_NEXUS_PATH)/board/anbernic/rg40xx-h/linux-patches/0002-rg35xx-enable-HDMI-LCD.patch"
    patch_dir = ROOT / "external/board/anbernic/rg40xx-h/linux-patches/upstream"
    upstream_patches = sorted(patch_dir.glob("*.patch"))
    if (patch_dir / "018-0154-rocknix-dt-id.patch").exists():
        fail("Rocknix DT ID patch is not part of the RG40XX H build; its ID is defined by the board DTS")
    if len(upstream_patches) != 54:
        fail(f"expected 54 vendored upstream, trial and local compatibility patches, found {len(upstream_patches)}")
    for patch in (
        "009-0140-arm64-dts-h700-add-rocknix-singleadc-joypad.patch",
        "050a-0900-arm64-dts-h700-label-rg35xx-leds-node.patch",
        "053-paperplane-2009-mipi-panel-timing-logs.patch",
        "054-paperplane-2017-rgb-panel-orientation.patch",
        "055-paperplane-2023-mmc-pwrseq-scan.patch",
        "056-nexus-h700-dtb-overlay-base-symbols.patch",
    ):
        candidate = patch_dir / patch
        if not candidate.is_file():
            fail(f"trial PaperPlane patch is missing {patch}")
        check_patch_hunk_counts(candidate)
    for patch in (
        "011-2018-input-joystick-add-the-rocknix-singleadc-joypad-driver.patch",
        "012-2021-input-rocknix-singleadc-joypad-learnt-stick-centre-and-range.patch",
        "033-0204-dts-Enable-hdmi-sound.patch",
    ):
        if not (patch_dir / patch).is_file():
            fail(f"vendored kernel patch series is missing {patch}")
    overlay_patch = (patch_dir / "056-nexus-h700-dtb-overlay-base-symbols.patch").read_text()
    for token in (
        "DTC_FLAGS_sun50i-h700-anbernic-rg40xx-h += -@",
        "DTC_FLAGS_sun50i-h700-anbernic-rg40xx-h-v2-panel += -@",
    ):
        if token not in overlay_patch:
            fail("RG40XX H base DTBs must emit symbols for the external DDR3 overlay")

    local_series = "$(BR2_EXTERNAL_NEXUS_PATH)/board/anbernic/rg40xx-h/linux-patches/upstream"
    if local_series not in defconfig or "https://raw.githubusercontent.com" in defconfig:
        fail("kernel patch series must use the vendored local patch directory")
    if defconfig.index(local_de33) > defconfig.index(local_series):
        fail("NEXUS DE33 patch must be applied before the vendored upstream series")
    folder_map = (ROOT / "external/package/nexus-launcher/src/sd2-folders.conf").read_text()
    if "gba|gameboyadvance" not in folder_map or "nes|famicom" not in folder_map:
        fail("second-card folder aliases are incomplete")

    if "BR2_PACKAGE_NEXUS_PANEL_FIRMWARE=y" not in defconfig:
        fail("panel firmware package is not enabled in the RG40XX H defconfig")
    if local_de33 not in defconfig:
        fail("corrected DE33 patch is not referenced as a local external-tree patch")
    de33_patch = (ROOT / "external/board/anbernic/rg40xx-h/linux-patches/0002-rg35xx-enable-HDMI-LCD.patch").read_text()
    if "@@ -532,7 +528,6 @@ static int sun8i_mixer_bind" not in de33_patch or "plane_cnt + 1, sizeof(*planes)" not in de33_patch:
        fail("DE33 mixer hunk header is not corrected")

    package_mk = (PKG / "nexus-panel-firmware.mk").read_text()
    if "/lib/firmware/panels/" not in package_mk:
        fail("package does not install firmware at the kernel-requested path")

    image_script = (ROOT / "scripts/make-sd-images.sh").read_text()
    if "nexus-os-rg40xx-h-universal-ab.img" not in image_script or 'cp "$ROOTFS" "$input/rootfs.ext4"' not in image_script:
        fail("SD image builder does not package the full A/B root filesystem image")

    ab_boot_mk = (ROOT / "external/package/nexus-ab-boot-files/nexus-ab-boot-files.mk").read_text()
    if "pp_panel=${panel_boot}" not in ab_boot_mk:
        fail("extlinux APPEND does not pass the PE6 panel selection to Linux")
    panel_swap = (ROOT / "external/package/nexus-base/nexus-panel-swap").read_text()
    if "pp_panel=" not in panel_swap or "extlinux/panel-swap" not in panel_swap or "/dev/mmcblk0p1" not in panel_swap:
        fail("Linux does not persist the Volume Down panel swap on BOOT")
    if "LINUX /boot/Image" not in ab_boot_mk or "panel_pe6_or_low" not in ab_boot_mk or "memory_type" not in ab_boot_mk:
        fail("A/B rootfs package does not stage the kernel and automatic panel/DRAM extlinux config")
    for dtb in (
        "sun50i-h700-anbernic-rg40xx-h-pe6-high-lpddr3.dtb",
        "sun50i-h700-anbernic-rg40xx-h-pe6-high-lpddr4.dtb",
        "sun50i-h700-anbernic-rg40xx-h-pe6-low-lpddr3.dtb",
        "sun50i-h700-anbernic-rg40xx-h-pe6-low-lpddr4.dtb",
    ):
        if dtb not in ab_boot_mk:
            fail(f"A/B rootfs package does not generate {dtb}")

    uboot_fragment = (ROOT / "external/package/nexus-uboot-h700/nexus-h700.fragment").read_text()
    if "sysboot mmc 0:${pp_slot}" not in uboot_fragment or "/boot/extlinux/extlinux.conf" not in uboot_fragment:
        fail("U-Boot does not load the extlinux configuration from the selected A/B slot")

    uboot_mk = (ROOT / "external/package/nexus-uboot-h700/nexus-uboot-h700.mk").read_text()
    uboot_fragment = (ROOT / "external/package/nexus-uboot-h700/nexus-h700.fragment").read_text()
    if "NEXUS_UBOOT_H700_VERSION = 2026.01" not in uboot_mk:
        fail("U-Boot version does not match the upstream H700 detection patch series")
    if "CONFIG_SUNXI_DRAM_H616_STRAP=y" not in uboot_fragment or "CONFIG_SUNXI_H700_PANEL_ID=y" not in uboot_fragment:
        fail("universal U-Boot DRAM and PE6 detection are not enabled")
    if "CONFIG_CMD_PPSLOT=y" not in uboot_fragment or "CONFIG_CMD_SYSBOOT=y" not in uboot_fragment:
        fail("U-Boot A/B boot selection and extlinux path are not enabled")

    print("RG40XX H: oba firmware LCD, automatyczny PE6/DRAM i A/B przeszły kontrole statyczne.")


if __name__ == "__main__":
    main()
