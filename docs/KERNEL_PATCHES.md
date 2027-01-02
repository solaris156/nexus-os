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


## RG40XX H — PaperPlane hardware additions

The RG40XX H defconfig also pins two PaperPlaneOS patches at commit
`0ea4e485c7ed91df84a8af4f9077f150ef0f0199`:
- `2018-input-joystick-add-the-rocknix-singleadc-joypad-driver.patch`
  (ROCKNIX driver origin commit `ac1be0fa0c4e1f7feb9a900fc428d7ac6014029c`);
- `2021-input-rocknix-singleadc-joypad-learnt-stick-centre-and-range.patch`.

They provide the single-ADC gamepad driver and calibrated stick handling for
the existing RG40XX H Device Tree node. The same board DTS imports the
PaperPlane second-SD-slot and GPU OPP include files. These patches are pinned
but are not considered validated until they apply and compile against Linux
7.3.5 and the input, SD, HDMI and GPU paths are tested on the handheld.


## Vendored H700 upstream patch series

The RG40XX H defconfig now references the NEXUS-local DE33 patch followed
by the local directory
`external/board/anbernic/rg40xx-h/linux-patches/upstream/`. The directory
contains 53 patches: 51 imported from immutable Batocera and PaperPlane sources, plus two NEXUS adaptations. One adds the ROCKNIX joypad Device Tree node (based on `solaris156/rg40xxh-os` patch 0020); another exposes the inherited `leds` node label (based on `solaris156/rg40xxh-os` patch 0025). The UART5 PH2/PH3 pinctrl group is defined directly in the RG40XX H board DTS under `&pio`, following ROCKNIX H700 patch `0153-enable-rgb-leds.patch` (source commit `40f91520dc917c7fca6b13c0caea8c0ea213ba6a`). It is board-specific configuration and must not be added to the shared H616 SoC DTSI.
Their original repository, commit and source path are recorded in the
directory README. Numeric prefixes preserve the order from the original
defconfig.

This removes per-patch downloads from raw.githubusercontent.com and makes
the kernel patch set available in the repository checkout. Buildroot still
downloads the Linux source archive through its normal source mirror.
