# H700 kernel patch set

NEXUS uses Linux 7.3.5 with a kernel configuration and H700 patch series pinned
to Batocera repository commit:

    9d095092efac5fcda7478e77b3becdba81a01006

The immutable patch URLs are recorded in
external/configs/nexus_rg40xx_h_defconfig under BR2_LINUX_KERNEL_PATCH.
Buildroot downloads and applies these patches after unpacking the kernel.

This patch set is used by Batocera's H700 Buildroot board and covers common
H700 hardware enablement, including the custom MIPI panel driver, joypad,
PWM/backlight, battery/charger and other platform integration. It contains
changes for several H700 handhelds, not only RG40XX H.

The full kernel configuration and common fragment are stored locally:
- linux-sun50i-h700.config
- linux-defconfig-fragment.config

Before updating the pin:
1. Check the upstream H700 board configuration and patch order.
2. Confirm all patches still apply to the selected Linux version.
3. Rebuild the kernel and inspect the resulting DTBs and modules.
4. Test display, controls, Wi-Fi, Bluetooth, audio, battery and suspend on the
   actual RG40XX H hardware.

Upstream source and licensing information:
https://github.com/batocera-linux/batocera.linux/tree/9d095092efac5fcda7478e77b3becdba81a01006/board/batocera/allwinner/h700/linux_patches
