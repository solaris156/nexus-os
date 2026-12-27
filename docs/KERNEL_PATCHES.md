# H700 kernel patch set

NEXUS uses Linux 7.3.5 with a kernel configuration and H700 patch series pinned
to Batocera repository commit:

    9d095092efac5fcda7478e77b3becdba81a01006

The immutable patch URLs are recorded in
external/configs/nexus_rg40xx_h_defconfig under BR2_LINUX_KERNEL_PATCH.
Buildroot downloads and applies these patches after unpacking the kernel.

The active defconfig currently contains 48 pinned patch URLs. Three previously
listed candidates (0154-rocknix-dt-id, 0159-keep-the-second-sd-card-powered,
and 0162-release-lcd0-pads) were removed from the active series after the
repository audit marked them non-applicable to the selected kernel source.
They must not be reintroduced without a clean-tree applicability test and
review of whether their functionality is already present upstream.

This patch set covers common H700 hardware enablement, including the custom
MIPI panel driver, joypad, PWM/backlight, battery/charger and other platform
integration. It contains changes for several H700 handhelds, not only RG40XX H.

The full kernel configuration and common fragment are stored locally:
- linux-sun50i-h700.config
- linux-defconfig-fragment.config

Before updating the pin:
1. Check the upstream H700 board configuration and patch order.
2. Apply the complete series to a clean Linux 7.3.5 source tree.
3. Confirm there are no rejected hunks or patch fuzz that changes semantics.
4. Rebuild the kernel and inspect the resulting DTBs and modules.
5. Test display, controls, Wi-Fi, Bluetooth, audio, battery and suspend on the
   actual RG40XX H hardware.

Upstream source and licensing information:
https://github.com/batocera-linux/batocera.linux/tree/9d095092efac5fcda7478e77b3becdba81a01006/board/batocera/allwinner/h700/linux_patches
