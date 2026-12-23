# RG40XX H Buildroot board support

This is the Buildroot external-tree board directory. The top-level board
notes in /board are documentation only.

## Mainline baseline
- Kernel source baseline: Linux 7.3.5 (pinned in the device defconfig).
- Architecture: AArch64 Cortex-A53.
- Device trees: standard RG40XX H and v2-panel variant.
- GPU: DRM Panfrost.
- Bootloader: not yet integrated; a matching H700 U-Boot/TF-A build is required.

## Hardware variants that must remain explicit
- LPDDR3 vs LPDDR4: U-Boot SPL DRAM initialization differs.
- Standard vs v2 LCD panel: the DTB compatible string differs.
- Wi-Fi/Bluetooth: the RG35XX Plus-derived device tree describes an RTL8821CS
  SDIO/UART combination, but the exact RG40XX H board revision must be checked.

Do not publish a flashable image until DRAM and panel variants are known and
the U-Boot, TF-A, kernel, DTB, initramfs/rootfs and partition map are matched.
