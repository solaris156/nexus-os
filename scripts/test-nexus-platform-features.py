#!/usr/bin/env python3
"""Static integration checks for H700 power, Bluetooth, resume, A/B and LEDs."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def read(path):
    return (ROOT / path).read_text()

def require(path, tokens):
    content = read(path)
    for token in tokens:
        if token not in content:
            raise SystemExit(f"{path}: missing {token}")

def main():
    board_dts_path = "external/board/anbernic/rg40xx-h/dts/allwinner/sun50i-h700-anbernic-rg40xx-h.dts"
    board_dts = read(board_dts_path)
    require(board_dts_path, [
        '#include "allwinner/sun50i-h700-anbernic-rg35xx-plus.dts"',
        "uart5_ph_pins: uart5-ph-pins",
        'pins = "PH2", "PH3";',
        'function = "uart5";',
        "pinctrl-0 = <&uart5_ph_pins>;",
        'status = "okay";',
    ])
    if "serial1 = &uart5;" in board_dts:
        raise SystemExit("UART5 must not be aliased as the Bluetooth UART")
    uart5_block = board_dts.split("&uart5 {", 1)[1].split("&panel {", 1)[0]
    if "bluetooth {" in uart5_block or "rtl8723bs-bt" in uart5_block or "rtl8821cs-bt" in uart5_block:
        raise SystemExit("Bluetooth must remain on UART1 from the upstream H700 base DTS; UART5 is reserved for MCU/RGB")
    require("external/board/anbernic/rg40xx-h/linux-sun50i-h700.config", [
        "CONFIG_BT_HCIUART=y", "CONFIG_BT_HCIUART_3WIRE=y",
        "CONFIG_BT_HCIUART_RTL=y", "CONFIG_BT_HCIUART_SERDEV=y",
    ])
    require("external/configs/nexus_rg40xx_h_defconfig", [
        "BR2_PACKAGE_BLUEZ5_UTILS=y", "BR2_PACKAGE_PIPEWIRE=y",
        "BR2_PACKAGE_WIREPLUMBER=y", "BR2_PACKAGE_LINUX_FIRMWARE_RTL_88XX_BT=y",
    ])
    require("external/package/nexus-retroarch/retroarch.cfg", [
        'network_cmd_enable = "true"', 'input_menu_toggle_gamepad_combo = "2"',
        'savestate_auto_save = "true"', 'savestate_auto_load = "true"',
    ])
    retroarch_cfg = read("external/package/nexus-retroarch/retroarch.cfg")
    if 'video_driver = "gl"' not in retroarch_cfg or 'video_context_driver = "kms"' not in retroarch_cfg:
        raise SystemExit("RetroArch must use the GL video driver with the KMS context")
    require("external/package/nexus-retroarch/nexus-retroarch.mk", [
        "--enable-networking",
    ])
    retroarch_mk = (ROOT / "external/package/nexus-retroarch/nexus-retroarch.mk").read_text()
    if "raw.githubusercontent.com" in retroarch_mk or "NEXUS_RETROARCH_PATCH =" in retroarch_mk:
        raise SystemExit("RetroArch patches must be local package files, not raw GitHub downloads")
    require("external/package/nexus-retroarch/030-nci-bind-loopback.patch", [
        'socket_init((void**)&res, port, "127.0.0.1"',
    ])
    retroarch_patches = list((ROOT / "external/package/nexus-retroarch/upstream").glob("*.patch"))
    if len(retroarch_patches) != 29:
        raise SystemExit(f"Expected 29 vendored RetroArch patches, found {len(retroarch_patches)}")
    retroarch_local_patches = list((ROOT / "external/package/nexus-retroarch").glob("*.patch"))
    if len(retroarch_local_patches) != 30:
        raise SystemExit(f"Expected 30 top-level RetroArch patches, found {len(retroarch_local_patches)}")
    launcher = read("external/package/nexus-launcher/src/main.cpp")
    require("external/package/nexus-launcher/src/main.cpp", [
        "/userdata/system/last-game", "Wznów ostatnią grę",
        "/usr/sbin/ppbootctl boot", "SDL_CONTROLLER_BUTTON_GUIDE",
        "Nie udało się uruchomić programu.",
    ])
    require("external/package/nexus-launcher/src/systems.conf", [
        "ports|Porty gier PortMaster||.sh",
    ])
    if "else if (button == SDL_CONTROLLER_BUTTON_B) powerConfirm = true;" in launcher:
        raise SystemExit("B must navigate back, not request poweroff")
    if 'system.id == "resume" || system.id == "apps" || system.id == "portmaster"' not in launcher:
        raise SystemExit("special launcher tiles must not create ROM directories")
    app_manager = read("external/package/nexus-app-manager/src/main.cpp")
    for token in ("startTask(", "collectTask(", "std::thread", "SDLK_t", "SDL_CONTROLLER_BUTTON_LEFTSHOULDER"):
        if token not in app_manager:
            raise SystemExit(f"App Manager missing async/PortMaster control: {token}")
    if "else if (button == SDL_CONTROLLER_BUTTON_START)" not in launcher:
        raise SystemExit("START must remain the explicit poweroff shortcut")
    require("external/package/nexus-base/S02nexus-data", [
        "odmawiam zapisu do partycji systemowej",
        "nie tworzę katalogów na rootfs",
    ])
    require("external/package/nexus-launcher/S99nexus-launcher", [
        "partycja /userdata nie jest zamontowana",
        'while [ ! -e "$STOPFILE" ]',
        "trap stop_child HUP INT TERM",
        "ponawiam za 2 sekundy",
    ])
    require("external/package/nexus-portmaster/S03nexus-portmaster", [
        "partycja /userdata nie jest zamontowana",
    ])
    require("external/package/nexus-launcher/S99nexus-launcher", [
        "STOPFILE=/run/nexus-launcher.stop", "ponawiam za 2 sekundy", "trap stop_child HUP INT TERM",
    ])
    require("external/package/nexus-base/nexus-wifi", [
        "trap 'restore_terminal' EXIT",
        "while [ \"$n\" -lt 20 ]",
    ])
    require("external/package/nexus-base/S40nexus-wifi", [
        "while [ \"$n\" -lt 15 ]",
    ])
    require("external/package/nexus-base/nexus-game-switcher", [
        "SAVE_STATE", "LOAD_CONTENT", "<system-id>", "/etc/nexus/retroarch.cfg",
    ])
    require("external/package/nexus-base/nexus-suspend", [
        "/sys/power/mem_sleep", "deep", "echo mem",
    ])
    require("external/package/nexus-uboot-h700/nexus-h700.fragment", [
        "CONFIG_SUNXI_DRAM_H616_STRAP=y", "CONFIG_SUNXI_H700_PANEL_ID=y",
        "CONFIG_CMD_PPSLOT=y", "CONFIG_CMD_SYSBOOT=y",
    ])
    require("external/package/nexus-uboot-h700/nexus-uboot-h700.mk", [
        "NEXUS_UBOOT_H700_VERSION = 2026.01",
        "SUNXI_SUSPEND_STUB=", "SUNXI_SUSPEND_STUB2=",
        "0002-allwinner-h616-psci-system-suspend.patch",
    ])
    require("external/package/nexus-uboot-h700/tf-a/0002-allwinner-h616-psci-system-suspend.patch", [
        "SUNXI_SYSTEM_SUSPEND", "sunxi_system_suspend_init",
    ])
    require("external/package/nexus-base/nexus-update", [
        "sha256sum", "ppbootctl trial", "p2", "p4", "cmp -n",
    ])
    require("external/board/anbernic/rg40xx-h/genimage.cfg", [
        "partition rootfs_a", "partition userdata", "partition rootfs_b",
    ])
    require("external/configs/nexus_rg40xx_h_defconfig", [
        "BR2_PACKAGE_NEXUS_AB_BOOT_FILES=y",
    ])
    require("external/package/nexus-ab-boot-files/nexus-ab-boot-files.mk", [
        "LINUX /boot/Image", "panel_pe6_or_low", "memory_type",
        "sun50i-h700-anbernic-rg40xx-h-pe6-high-lpddr3.dtb",
        "sun50i-h700-anbernic-rg40xx-h-pe6-low-lpddr4.dtb",
    ])
    require("external/package/nexus-uboot-h700/nexus-h700.fragment", [
        "sysboot mmc 0:${pp_slot}", "/boot/extlinux/extlinux.conf",
    ])
    require("scripts/make-sd-images.sh", [
        'cp "$ROOTFS" "$input/rootfs.ext4"',
        "nexus-os-rg40xx-h-universal-ab.img",
    ])
    require("external/package/nexus-base/nexus-led", [
        "/sys/class/leds", "heartbeat",
    ])
    require("external/package/nexus-base/nexus-panel-swap", [
        "pp_panel=", "extlinux/panel-swap", "/dev/mmcblk0p1",
    ])
    # The current upstream RG40XX H DTS exposes discrete GPIO LEDs, not an RGB LED controller.
    dts = board_dts
    if "ledc" in dts.lower() or "aw200" in dts.lower():
        raise SystemExit("Re-audit LED hardware: unexpected RGB controller node appeared")
    print("NEXUS H700 feature integration checks passed.")

if __name__ == "__main__":
    main()
