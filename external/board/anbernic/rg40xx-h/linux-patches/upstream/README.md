# Vendored H700 Linux patch series

This directory contains the exact patch files referenced by the RG40XX H
defconfig, copied from immutable upstream Git commits. The numeric prefix
defines the local application order. Buildroot applies this directory
lexicographically after the NEXUS-local DE33 patch. The 037b Cedrus
clock-rate patch is intentionally placed before 038 because the H616
variant patch depends on the H6 clock-rate change.

The patch contents retain their upstream headers and attribution. Do not
rename the source patch inside its header or remove copyright notices.

The purpose of vendoring is build reproducibility: CI no longer needs to
download dozens of individual patch files from raw.githubusercontent.com.
The Linux kernel source archive remains fetched through Buildroot's normal
source mirror and its configured hash policy.

The Rocknix `rocknix-dt-id` property is defined directly in the NEXUS RG40XX H board Device Tree. The generic Rocknix patch that adds IDs to RG35XX 2024, RG35XX Plus and RG35XX SP is intentionally excluded from this RG40XX H patch series: those upstream DTS files are not the board definition built here, and their contexts differ in the pinned kernel source.

| Local file | Upstream repository | Pinned commit | Original path |
|---|---|---|---|
| 001-0007-rg35xx-add-GPU-opp.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0007-rg35xx-add-GPU-opp.patch` |
| 002-0008-v8_20260804_james_hilliard1_introduce_allwinner_h616_pwm_controller.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0008-v8_20260804_james_hilliard1_introduce_allwinner_h616_pwm_controller.patch` |
| 003-0010-rg35xx-enable-pwm-backlight.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0010-rg35xx-enable-pwm-backlight.patch` |
| 004-0040-Revert-usb-musb-Fix-hardware-lockup-on-first-Rx-endp.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0040-Revert-usb-musb-Fix-hardware-lockup-on-first-Rx-endp.patch` |
| 005-0110-v2_20250226_kikuchan98_drm_panel_add_generic_mipi_panel_driver.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0110-v2_20250226_kikuchan98_drm_panel_add_generic_mipi_panel_driver.patch` |
| 006-0111-rg35xx-2024-use-panel-mipi-dpi-spi-driver.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0111-rg35xx-2024-use-panel-mipi-dpi-spi-driver.patch` |
| 007-0124-battery-name.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0124-battery-name.patch` |
| 008-0126-20241018_macroalpha82_rg35xx_add_additional_hardware_support.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0126-20241018_macroalpha82_rg35xx_add_additional_hardware_support.patch` |
| 010-0141-input-joystick-add-paperplane-shared-stick-header.patch | `PaperPlaneOS/paperplane` | `6c6adca8998951b16df7e0faf4598e38057557f9` | `packages/linux/patches/0004-input-joystick-shared-analog-stick-shaping.patch` |
| 011-2018-input-joystick-add-the-rocknix-singleadc-joypad-driver.patch | `PaperPlaneOS/paperplane` | `0ea4e485c7ed91df84a8af4f9077f150ef0f0199` | `chips/h700/kernel/patches/2018-input-joystick-add-the-rocknix-singleadc-joypad-driver.patch` |
| 012-2021-input-rocknix-singleadc-joypad-learnt-stick-centre-and-range.patch | `PaperPlaneOS/paperplane` | `0ea4e485c7ed91df84a8af4f9077f150ef0f0199` | `chips/h700/kernel/patches/2021-input-rocknix-singleadc-joypad-learnt-stick-centre-and-range.patch` |
| 013-0144-Update-sun50i-h700-anbernic-rg35xx-h.dts.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0144-Update-sun50i-h700-anbernic-rg35xx-h.dts.patch` |
| 015-0151-phy-fix-OTG-host-mode.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0151-phy-fix-OTG-host-mode.patch` |
| 016-0152-rg35xx-2024-enable-usb-otg.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0152-rg35xx-2024-enable-usb-otg.patch` |
| 019-0155-sun4i-set-rgb-connector-as-DSI.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0155-sun4i-set-rgb-connector-as-DSI.patch` |
| 020-0156-rg35xx-plus-add-pcf8563-rtc.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0156-rg35xx-plus-add-pcf8563-rtc.patch` |
| 021-0157-input-axp20x-pek-do-not-report-the-key-press-that-woke-the-system.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0157-input-axp20x-pek-do-not-report-the-key-press-that-woke-the-system.patch` |
| 022-0158-mmc-sunxi-mmc-mask-data0-when-updating-the-clock-on-h616-emmc.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0158-mmc-sunxi-mmc-mask-data0-when-updating-the-clock-on-h616-emmc.patch` |
| 023-0159-arm64-dts-rg35xx-2024-keep-the-second-sd-card-powered.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0159-arm64-dts-rg35xx-2024-keep-the-second-sd-card-powered.patch` |
| 024-0160-phy-sun4i-usb-disable-the-clock-that-was-enabled.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0160-phy-sun4i-usb-disable-the-clock-that-was-enabled.patch` |
| 025-0161-drm-sun4i-gate-the-display-pipeline-across-system-suspend.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0161-drm-sun4i-gate-the-display-pipeline-across-system-suspend.patch` |
| 026-0162-pinctrl-sunxi-release-the-lcd0-pads-while-the-panel-is-off.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0162-pinctrl-sunxi-release-the-lcd0-pads-while-the-panel-is-off.patch` |
| 027-0163-asoc-sun4i-codec-suspend-the-codec-and-switch-the-amplifier-supply.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0163-asoc-sun4i-codec-suspend-the-codec-and-switch-the-amplifier-supply.patch` |
| 028-0164-clk-sunxi-ng-h616-register-cpu-pll-notifier-before-mux-notifier.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0164-clk-sunxi-ng-h616-register-cpu-pll-notifier-before-mux-notifier.patch` |
| 029-0165-clk-sunxi-ng-h616-gate-the-plls-with-their-output-enable-bit.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0165-clk-sunxi-ng-h616-gate-the-plls-with-their-output-enable-bit.patch` |
| 030-0166-clk-sunxi-ng-h616-register-gpu-pll-notifier-before-mux-notifier.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0166-clk-sunxi-ng-h616-register-gpu-pll-notifier-before-mux-notifier.patch` |
| 031-0200-h700-update-opps.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0200-h700-update-opps.patch` |
| 032-0203-sound-soc-Add-sunxi_v2-for-h616-ahub.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0203-sound-soc-Add-sunxi_v2-for-h616-ahub.patch` |
| 033-0204-dts-Enable-hdmi-sound.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0204-dts-Enable-hdmi-sound.patch` |
| 034-0210-h616-cpu-opp-mark-480MHz-as-suspend-opp.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0210-h616-cpu-opp-mark-480MHz-as-suspend-opp.patch` |
| 035-0302-bato-input-add-input-polldev-driver.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0302-bato-input-add-input-polldev-driver.patch` |
| 036-0304-bato-input-adc-keys-redirect-keycode-316-to-rocknix-joypad.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0304-bato-input-adc-keys-redirect-keycode-316-to-rocknix-joypad.patch` |
| 037-0305-bato-arm64-dts-sun50i-h616-add-vpu-node.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0305-bato-arm64-dts-sun50i-h616-add-vpu-node.patch` |
| 037b-0312-bato-media-cedrus-Increase-H6-clock-rate.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0312-bato-media-cedrus-Increase-H6-clock-rate.patch` |
| 038-0306-bato-drv-staging-media-sunxi-cedrus-add-H616-variant.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0306-bato-drv-staging-media-sunxi-cedrus-add-H616-variant.patch` |
| 039-0307-bato-dma-sun6i-dma-add-sun50i-h616-support.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0307-bato-dma-sun6i-dma-add-sun50i-h616-support.patch` |
| 040-0308-bato-media-Add-NV12-and-P010-AFBC-compressed-formats.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0308-bato-media-Add-NV12-and-P010-AFBC-compressed-formats.patch` |
| 041-0309-bato-media-cedrus-add-format-filtering-based-on-depth-and-src-format.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0309-bato-media-cedrus-add-format-filtering-based-on-depth-and-src-format.patch` |
| 042-0310-bato-media-cedrus-Don-t-CPU-map-source-buffers.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0310-bato-media-cedrus-Don-t-CPU-map-source-buffers.patch` |
| 043-0311-bato-media-cedrus-Implement-AFBC-YUV420-formats-for-H265.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0311-bato-media-cedrus-Implement-AFBC-YUV420-formats-for-H265.patch` |
| 045-0313-bato-of-property-fw_devlink-Support-allwinner-sram-links.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0313-bato-of-property-fw_devlink-Support-allwinner-sram-links.patch` |
| 046-0314-bato-Fix-broken-allwinner-sram-dependency-on-h616-h618.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0314-bato-Fix-broken-allwinner-sram-dependency-on-h616-h618.patch` |
| 047-0315-bato-power-supply-axp20x-battery-report-full-when-axp717-finishes-charging.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0315-bato-power-supply-axp20x-battery-report-full-when-axp717-finishes-charging.patch` |
| 048-0316-bato-power-supply-axp20x-battery-set-the-axp717-termination-current.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0316-bato-power-supply-axp20x-battery-set-the-axp717-termination-current.patch` |
| 049-0317-bato-power-supply-axp20x-battery-load-the-axp717-fuel-gauge-model.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0317-bato-power-supply-axp20x-battery-load-the-axp717-fuel-gauge-model.patch` |
| 050-0318-bato-arm64-dts-rg35xx-2024-charge-at-the-vendor-current.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0318-bato-arm64-dts-rg35xx-2024-charge-at-the-vendor-current.patch` |
| 050a-0900-arm64-dts-h700-label-rg35xx-leds-node.patch | `solaris156/rg40xxh-os` | `main` (source patch commit `40f91520dc917c7fca6b13c0caea8c0ea213ba6a`) | `board/anbernic/rg40xxh/patches/linux/0025-enable-rgb-leds.patch` (minimal label-only adaptation) |
| 051-0901-dts-rg35xx-2024-fix-led-1-color.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0901-dts-rg35xx-2024-fix-led-1-color.patch` |
| 052-3000-bato-hid-playstation-add-rapture-cypher.patch | `batocera-linux/batocera.linux` | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/3000-bato-hid-playstation-add-rapture-cypher.patch` |

| 053-paperplane-2009-mipi-panel-timing-logs.patch | `PaperPlaneOS/paperplane` | `0ea4e485c7ed91df84a8af4f9077f150ef0f0199` | `chips/h700/kernel/patches/2009-drm-panel-mipi-log-the-prepare-and-enable-times.patch` |
| 054-paperplane-2017-rgb-panel-orientation.patch | `PaperPlaneOS/paperplane` | `0ea4e485c7ed91df84a8af4f9077f150ef0f0199` | `chips/h700/kernel/patches/2017-drm-sun4i-rgb-set-the-panel-orientation-before-registration.patch` |
| 055-paperplane-2023-mmc-pwrseq-scan.patch | `PaperPlaneOS/paperplane` | `0ea4e485c7ed91df84a8af4f9077f150ef0f0199` | `chips/h700/kernel/patches/2023-mmc-sunxi-mmc-leave-a-power-sequence-to-the-card-scan.patch` |
| 056-nexus-h700-dtb-overlay-base-symbols.patch | `solaris156/nexus-os` | local NEXUS fix | `arch/arm64/boot/dts/allwinner/Makefile` target-specific DTC flags for both RG40XX H base DTBs |

UART5 PH2/PH3 pinctrl is defined in the RG40XX H board DTS under `&pio`, following ROCKNIX H700 patch `0153-enable-rgb-leds.patch` (source commit `40f91520dc917c7fca6b13c0caea8c0ea213ba6a`). It is intentionally not added to the shared H616 SoC DTSI: the pin group is board configuration, not a generic SoC-level patch.

Total: 54 active pinned upstream, trial and local compatibility patches.
The suspend/display-clock patch (`025-0161`) is aligned with the pinned Linux 7.3.x TCON-top structure: its PM state fields follow the existing `tcon_map` member. Keep this context when rebasing the patch onto a different kernel version.
