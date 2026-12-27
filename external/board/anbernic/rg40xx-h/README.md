# RG40XX H Buildroot board support

This is the Buildroot external-tree board directory. The top-level board
notes in /board are documentation only.

## Mainline baseline
- Kernel source baseline: Linux 7.3.5 (pinned in the device defconfig).
- Architecture: AArch64 Cortex-A53.
- Device trees: standard RG40XX H and v2-panel variant.
- GPU userspace: Mesa Panfrost; actual rendering must be tested on hardware.
- Bootloader: NEXUS package builds separate H700 U-Boot/TF-A candidates for
  LPDDR3 and LPDDR4. This integration is present but not yet hardware-validated.

## Hardware variants that must remain explicit
- LPDDR3 vs LPDDR4: U-Boot SPL DRAM initialization differs. There is no
  automatic, verified DRAM detection in the current image builder.
- Standard vs v2 LCD panel: the DTB compatible string differs. The boot
  partition contains both DTBs. Set h700_model=rg40xx-h for the standard
  panel or h700_model=rg40xx-h-v2-panel for the v2 panel in nexus-boot.conf.
- Wi-Fi/Bluetooth: the RG35XX Plus-derived device tree describes an RTL8821CS
  SDIO/UART combination, but the exact RG40XX H board revision must be checked.

The image assembly script creates experimental candidates for both DRAM
variants. The current default panel setting is the standard RG40XX H panel;
edit nexus-boot.conf on the boot partition only after identifying the actual
panel revision.

Do not publish or flash an image until DRAM and panel variants are known and
the U-Boot, TF-A, kernel, DTB, rootfs and partition map are matched. Initial
tests must use a separate microSD card.
