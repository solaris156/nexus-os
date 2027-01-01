# Hardware stack decision record

Date: 2026-12-23

## Target facts
The manufacturer lists the RG40XX H with Allwinner H700, four Cortex-A53
cores, Mali-G31 MP2, 1 GB RAM and a 640x480 display. These are product-level
specifications; board revision, panel revision, DRAM type and peripheral
variants must still be identified on the actual unit.

## Candidate stacks

### Mainline Linux
ROCKNIX documents a mainline Linux + Panfrost stack for the RG40XX H.
Batocera's H700 Buildroot board configuration also demonstrates a mainline
kernel, H700 device trees, Panfrost/Mesa and an Anbernic H700 U-Boot package.
This is the preferred NEXUS direction.

### Vendor BSP
KNULLI documents an Allwinner BSP 4.9.170 stack and notes that its releases
use bootloader/kernel binaries extracted from stock firmware because Anbernic
has not published all required sources. This remains a fallback reference,
not a stack to mix with mainline components.

## Current NEXUS implementation
- Buildroot baseline: 2026.11.
- Linux kernel baseline: 7.3.5.
- Kernel config and H700 patch series pinned to Batocera commit
  9d095092efac5fcda7478e77b3becdba81a01006.
- Architecture: AArch64 Cortex-A53.
- GPU kernel driver: Panfrost.
- Device trees: RG40XX H standard panel and v2-panel variant.
- H700 patches include the MIPI panel driver, Rocknix joypad, PWM/backlight,
  H616/H700 clock/thermal/PM fixes, battery/charger updates and media support.
- Wi-Fi: RTL8821CS using rtw88_8821cs kernel support and matching firmware.
- Bluetooth: RTL8821CS HCI UART and matching Realtek firmware.
- U-Boot: mainline v2026.04 integration package.
- TF-A: lts-v2.14.3.
- H700 suspend stub: pinned source commit in the U-Boot package.
- Root filesystem: ext4 label NEXUSROOT.
- Boot partition: FAT32 label NEXUSBOOT.
- Raw SPL placement: 8 KiB offset, following the H700 image layout reference.
- Kernel root argument: /dev/mmcblk0p2 (SD root partition).

## Critical bootloader detail: DRAM
The H700 U-Boot package builds separate LPDDR3 and LPDDR4 SPL/U-Boot
variants. The wrong DRAM configuration can prevent boot. NEXUS creates
separate candidate images for each DRAM type; the user's actual variant
must be identified before flashing.

## Critical display detail: panel revision
The device-tree collection includes both
sun50i-h700-anbernic-rg40xx-h and
sun50i-h700-anbernic-rg40xx-h-v2-panel. The second DTS changes the panel
compatible string. The candidate image includes both DTBs. The selected
panel is set in nexus-boot.conf.

## Validation status
The CI build and image assembly must pass before any candidate is downloaded.
Even after CI passes, the images remain experimental until tested on the
physical RG40XX H. Host-side integration now includes both panel firmware tables, read-only second-SD discovery, configurable ROM folder aliases, a reversible CPU/GPU governor profile and a battery HUD. These are not yet hardware-validated. The repository still does not claim working suspend/resume, Bluetooth audio, HDMI audio or measured emulator performance.

## Upstream references
- ROCKNIX RG40XX H: https://rocknix.org/devices/anbernic/rg40xx-h/
- KNULLI RG40XX H: https://knulli.org/devices/anbernic/rg40xx-h/
- Batocera H700 Buildroot board: https://github.com/batocera-linux/batocera.linux/blob/master/configs/batocera-h700.board
- Batocera H700 U-Boot integration: https://github.com/batocera-linux/batocera.linux/tree/master/package/batocera/boot/uboot-anbernic-h700
- Buildroot releases: https://buildroot.org/download.html


## Upstream integration plan
See [UPSTREAM_INTEGRATION.md](UPSTREAM_INTEGRATION.md) for the adoption matrix covering PaperPlane, ROCKNIX, Batocera, KNULLI and muOS, including features deliberately deferred until U-Boot, frontend or physical-device testing is available.


## Nowe funkcje w gałęzi testowej

- U-Boot 2026.01: automatyczne rozpoznawanie LPDDR3/LPDDR4 i rewizji panelu PE6.
- Jeden obraz A/B: p1 BOOT, p2 SYSTEM-A, p3 USERDATA, p4 SYSTEM-B.
- `ppbootctl` i `nexus-update`: aktualizacja pełnego slotu (kernel, DTB i rootfs) z próbą i rollbackiem.
- Deep suspend przez TF-A SRAM stub; funkcja wymaga testów wybudzania.
- Bluetooth RTL8821CS przez serdev/H5, BlueZ i PipeWire.
- Wznowienie ostatniej gry i menu przełączania RetroArch.
- Sterowanie dostępnymi LED; pełne RGB nie jest opisane w aktualnym DTS.

## RetroArch graphics profile

The RetroArch package is configured for the NEXUS mainline graphics stack:
DRM/KMS + Mesa/Panfrost + GBM/EGL + OpenGL ES. Its runtime configuration
uses the GL video driver with the KMS context. The selected display connector
and mode remain automatic by default; optional runtime overrides are validated
before use. See [RETROARCH_GRAPHICS.md](RETROARCH_GRAPHICS.md) for the
comparison with ROCKNIX, Batocera, KNULLI and muOS and the hardware test plan.
