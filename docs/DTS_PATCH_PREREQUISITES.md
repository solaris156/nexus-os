# DTS patch prerequisites for NEXUS RG40XX H

The custom NEXUS DTS overlays three labels defined by the H700 Batocera patch
series. A clean Linux 7.3.5 extraction does not contain those labels, so the
DTS smoke test applies the matching prerequisite patches before invoking the
C preprocessor and dtc.

Pinned source: batocera-linux/batocera.linux commit
9d095092efac5fcda7478e77b3becdba81a01006.

Imported patch files:
- 0140: creates the ROCKNIX single-ADC joypad node and mux GPIO pinctrl.
- 0150: adds PWM2/PWM3 pinctrl entries used by force-feedback/rumble overlays.
- 0153: labels the RGB LED node and adds UART5 pinctrl/alias data.

These are applied in upstream order with fuzz disabled in the isolated
device-tree CI test only. This does not enable the complete Batocera patch
stack in the NEXUS kernel configuration. The complete stack still has
unresolved compatibility issues and must be reconciled separately.

The test validates DTS syntax and label resolution. It does not prove that
GPIO mapping, ADC calibration, PWM rumble or panel wiring is correct on
a physical RG40XX H.
