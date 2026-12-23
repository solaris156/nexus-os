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
This is the preferred NEXUS direction because it avoids depending on an
unmaintained vendor kernel for the long-term target.

### Vendor BSP
KNULLI documents an Allwinner BSP 4.9.170 stack and notes that its releases
use bootloader/kernel binaries extracted from stock firmware because Anbernic
has not published all required sources. This remains a fallback reference,
not a stack to mix with mainline components.

## Critical bootloader detail: DRAM
Batocera's H700 U-Boot package builds separate LPDDR3 and LPDDR4 SPL/U-Boot
variants. The wrong DRAM configuration can prevent boot. NEXUS must not assume
the DRAM type from the product listing. We need to identify the exact unit or
ship separately labelled, verified variants.

## Critical display detail: panel revision
The H700 device-tree collection includes both
sun50i-h700-anbernic-rg40xx-h and
sun50i-h700-anbernic-rg40xx-h-v2-panel. The second DTS changes the panel
compatible string. The correct DTB must be selected for the physical screen.
Do not guess based on model name alone.

## Current implementation decision
1. Pin Buildroot 2026.11 for the initial build baseline.
2. Build mainline Linux 7.3.5, AArch64 Cortex-A53 kernel and root filesystem.
3. Include both known RG40XX H panel DTBs in CI artifacts.
4. Continue with a matched H700 U-Boot/TF-A package that handles LPDDR3 and LPDDR4.
5. Keep panel variants explicit until the device revision is confirmed.
6. Do not copy proprietary bootloader binaries into the repository.
7. Do not assemble or publish a flashable image until the complete boot chain,
   rootfs, DTB, partition layout and recovery path are validated.

## Upstream references
- ROCKNIX RG40XX H device documentation:
  https://rocknix.org/devices/anbernic/rg40xx-h/
- KNULLI RG40XX H device documentation:
  https://knulli.org/devices/anbernic/rg40xx-h/
- Batocera H700 Buildroot board configuration:
  https://github.com/batocera-linux/batocera.linux/blob/master/configs/batocera-h700.board
- Batocera Anbernic H700 U-Boot package:
  https://github.com/batocera-linux/batocera.linux/tree/master/package/batocera/boot/uboot-anbernic-h700
- Buildroot releases:
  https://buildroot.org/download.html
