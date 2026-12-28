# NEXUS ROCKNIX H700 joypad component

This isolated component imports the H700 single-ADC driver from
`ROCKNIX/rocknix-joypad` at commit
`ac1be0fa0c4e1f7feb9a900fc428d7ac6014029c`. The source tarball SHA-256 is
pinned in the Buildroot hash file.

The package selects `DEVICE=H700`, so only
`rocknix-singleadc-joypad.ko` is built. The driver is GPL-2.0-or-later;
the source files carry SPDX identifiers. CREDITS records the Hardkernel
original driver and the deadzone enhancement contribution.

## Kernel dependency

The driver references the exported `joypad_input_g` symbol. The companion
kernel patch `0001-adc-keys-rocknix-joypad.patch` adds that symbol to
`drivers/input/keyboard/adc-keys.c` and redirects ADC keycode 316 to BTN_MODE.
The CI workflow applies only this patch to the selected Linux 7.3.5 baseline,
then builds the kernel and module. This is intentionally separate from the
full NEXUS patch stack, which still has an unresolved HDMI/LCD patch mismatch.

## Activation status

The package is not enabled in the default image. The NEXUS DTS overlay refers to labels supplied by the Batocera H700
prerequisite patches 0140 (joypad node), 0150 (PWM pinctrl) and 0153 (LED
label/UART5 pinctrl). Those patches are being validated in the separate
`component/device-tree-h700` branch against the exact Linux 7.3.5 source.
Do not enable the module until that DTS test passes and the pin/ADC mapping is
confirmed on the physical RG40XX H. Physical input, analog stick calibration, GPIO mapping,
suspend/resume and rumble require testing on the handheld.

Do not load the module on another device or board. Do not copy prebuilt
modules; Buildroot must build it against the exact NEXUS kernel.
