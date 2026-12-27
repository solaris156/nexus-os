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


## LCD panel firmware and variants

The two Device Trees select different firmware tables:
- `sun50i-h700-anbernic-rg40xx-h.dtb`: original RG40XX H panel.
- `sun50i-h700-anbernic-rg40xx-h-v2-panel.dtb`: v2 panel.

The `nexus-panel-firmware` Buildroot package generates both version-1
`.panel` files from the PaperPlaneOS descriptions. The build script also
places them in the Linux source tree before kernel configuration, so
`CONFIG_EXTRA_FIRMWARE` embeds them in the kernel for early panel probe. The
package additionally installs them under `/lib/firmware/panels/`. The panel
compatible string in the selected DTB must match the firmware filename.

Choose the default panel when building the SD images with
`NEXUS_PANEL=original` or `NEXUS_PANEL=v2`. Both DTBs are included in the
boot partition, so `nexus-boot.conf` can be edited later to select the other
one. There is no automatic panel detection in the current NEXUS boot path.

## DRAM variants

The image builder creates separate LPDDR3 and LPDDR4 images with their
matching U-Boot SPL variants. Identify the console's memory type before
choosing an image. This is not an automatic memory-detection mechanism.


## Additional H700 hardware integration

The RG40XX H DTS imports the second microSD-slot configuration and GPU OPP
table from PaperPlaneOS. It also enables the HDMI controller, connector and
the HDMI audio nodes provided by the already-pinned Batocera 0204 patch.
The GPIO/ADC gamepad node is backed by the PaperPlane-pinned ROCKNIX
single-ADC driver and its learned stick-centre/range patch.

These source imports are pinned to PaperPlaneOS commit
`0ea4e485c7ed91df84a8af4f9077f150ef0f0199`. They still require a successful
Linux 7.3.5 build and physical-device validation.
