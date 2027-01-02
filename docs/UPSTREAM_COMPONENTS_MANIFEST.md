# NEXUS OS — manifest zapożyczonych komponentów H700

SHA poniżej to Git blob SHA, nie SHA-256 pliku. Zgodność potwierdzono przez porównanie blob SHA kopii NEXUS z przypiętym drzewem źródłowym.

## Aktywna seria kernela

Katalog aktywny: `external/board/anbernic/rg40xx-h/linux-patches/upstream/`. Jest wskazany przez `BR2_LINUX_KERNEL_PATCH` w defconfig RG40XX H. Integracja z procesem budowania nie jest równoznaczna z potwierdzeniem działania sprzętowego.

| Projekt | Commit źródłowy | Oryginalny plik | Plik NEXUS | Git blob SHA |
|---|---|---|---|---|
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0007-rg35xx-add-GPU-opp.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/001-0007-rg35xx-add-GPU-opp.patch` | `70866a8dc7e2a795d8d79de8b7eeb3ceffe81474`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0008-v8_20260804_james_hilliard1_introduce_allwinner_h616_pwm_controller.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/002-0008-v8_20260804_james_hilliard1_introduce_allwinner_h616_pwm_controller.patch` | `52114d36954ab95d9a6c753de32139d347077fc9`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0010-rg35xx-enable-pwm-backlight.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/003-0010-rg35xx-enable-pwm-backlight.patch` | `476cd03b7393d7b7f69ddba1e6b1d4e6991ff55c` **ADAPTACJA NEXUS** |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0040-Revert-usb-musb-Fix-hardware-lockup-on-first-Rx-endp.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/004-0040-Revert-usb-musb-Fix-hardware-lockup-on-first-Rx-endp.patch` | `ea55d3cc930ca5557cee39a37ad9ae3c11584b27`  |
| Batocera | `0692a5b1d1e8db1fb5f1f759e9a295c75ada0732` | `board/batocera/allwinner/h700/linux_patches/0110-v2_20250226_kikuchan98_drm_panel_add_generic_mipi_panel_driver.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/005-0110-v2_20250226_kikuchan98_drm_panel_add_generic_mipi_panel_driver.patch` | `f659e5ab2cb2b68251b18f11b39bffa03c46d9cd` **1:1 — nowa wersja** |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0111-rg35xx-2024-use-panel-mipi-dpi-spi-driver.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/006-0111-rg35xx-2024-use-panel-mipi-dpi-spi-driver.patch` | `142a77a6df87db78c815de0114498c304d5e6a69`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0124-battery-name.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/007-0124-battery-name.patch` | `a9a07e18356a48b6c207041842d454d5151698b1`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0126-20241018_macroalpha82_rg35xx_add_additional_hardware_support.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/008-0126-20241018_macroalpha82_rg35xx_add_additional_hardware_support.patch` | `246340025bb6889cb1421db832fb364ce74dd027` **ADAPTACJA NEXUS — hunk MMC2 przeniesiony za DTS LCD; USB host przeniesiony do DTS RG40XX H** |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0126-20241018_macroalpha82_rg35xx_add_additional_hardware_support.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream-batocera-1to1/0126-20241018_macroalpha82_rg35xx_add_additional_hardware_support.patch` | `4afb09aa5ba79093e8b2229cabea3cb54a11242c` **ORYGINAŁ 1:1 — pełna seria 1/4–4/4, nieaktywna w buildzie** |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0127-enable-mmc1-for-RG35XX-2024.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream-original/009-0127-enable-mmc1-for-RG35XX-2024.patch` | `27bc856b690abb1b2ef8571f5f0e62c6a856ff43` **ORYGINAŁ 1:1, zachowany poza aktywną serią: Linux 7.3.5 ma już pełny węzeł MMC1/Wi-Fi w dziedziczonym DTS; CI sprawdza jego kompletność po ekstrakcji kernela** |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0140-rg35xx-2024-use-rocknix-joypad-driver.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/010-0140-rg35xx-2024-use-rocknix-joypad-driver.patch` | `d61a389583e4c3ab2c84cede085e4671cc352633`  |
| PaperPlane | `0ea4e485c7ed91df84a8af4f9077f150ef0f0199` | `chips/h700/kernel/patches/2018-input-joystick-add-the-rocknix-singleadc-joypad-driver.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/011-2018-input-joystick-add-the-rocknix-singleadc-joypad-driver.patch` | `6776eda4aa305591aa5ffe1ecbd7462e3115ef54`  |
| PaperPlane | `0ea4e485c7ed91df84a8af4f9077f150ef0f0199` | `chips/h700/kernel/patches/2021-input-rocknix-singleadc-joypad-learnt-stick-centre-and-range.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/012-2021-input-rocknix-singleadc-joypad-learnt-stick-centre-and-range.patch` | `b72d9a2480fb166720a95c11dbf2a56614500d66`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0144-Update-sun50i-h700-anbernic-rg35xx-h.dts.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/013-0144-Update-sun50i-h700-anbernic-rg35xx-h.dts.patch` | `e55c23c7bc0469b4cf7c45836225aa7ccaab599c`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0150-add-forcefeedback.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/014-0150-add-forcefeedback.patch` | `05c93bf8a5047c0bde3a029708760390c51cd559`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0151-phy-fix-OTG-host-mode.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/015-0151-phy-fix-OTG-host-mode.patch` | `859934890dd61a5d4b9245acab08514765c00142`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0152-rg35xx-2024-enable-usb-otg.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/016-0152-rg35xx-2024-enable-usb-otg.patch` | `9dc9640898a8ba1e7ccc77d18567dbea634071c2`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0153-enable-rgb-leds.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/017-0153-enable-rgb-leds.patch` | `1e4cf9c2301a42823074cde8b336fd4edb043eac`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0154-rocknix-dt-id.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/018-0154-rocknix-dt-id.patch` | `633879c65f70ac2f2ce37669833b96919a823460`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0155-sun4i-set-rgb-connector-as-DSI.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/019-0155-sun4i-set-rgb-connector-as-DSI.patch` | `a6111e7604d76b945a184d38d4191ea7a61d2888`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0156-rg35xx-plus-add-pcf8563-rtc.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/020-0156-rg35xx-plus-add-pcf8563-rtc.patch` | `da8c74f5adae0931d42f825e905c0759dd9d0440`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0157-input-axp20x-pek-do-not-report-the-key-press-that-woke-the-system.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/021-0157-input-axp20x-pek-do-not-report-the-key-press-that-woke-the-system.patch` | `8416cddc255161862650549ded16617178bd00c3`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0158-mmc-sunxi-mmc-mask-data0-when-updating-the-clock-on-h616-emmc.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/022-0158-mmc-sunxi-mmc-mask-data0-when-updating-the-clock-on-h616-emmc.patch` | `d48b97349073954d8313d48a839e51257e9f23ee`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0159-arm64-dts-rg35xx-2024-keep-the-second-sd-card-powered.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/023-0159-arm64-dts-rg35xx-2024-keep-the-second-sd-card-powered.patch` | `2007227496a1bb1142c1d863d0c11bf4ca4880a9`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0160-phy-sun4i-usb-disable-the-clock-that-was-enabled.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/024-0160-phy-sun4i-usb-disable-the-clock-that-was-enabled.patch` | `26c938c25f9d8205ada0b1cfe758cb73997b9817`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0161-drm-sun4i-gate-the-display-pipeline-across-system-suspend.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/025-0161-drm-sun4i-gate-the-display-pipeline-across-system-suspend.patch` | `5198c6484d795cbaa8f1b342b99af055a18fa07f`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0162-pinctrl-sunxi-release-the-lcd0-pads-while-the-panel-is-off.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/026-0162-pinctrl-sunxi-release-the-lcd0-pads-while-the-panel-is-off.patch` | `dec5a5de4a04875717578b1a6df3cff3dd5f3c31`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0163-asoc-sun4i-codec-suspend-the-codec-and-switch-the-amplifier-supply.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/027-0163-asoc-sun4i-codec-suspend-the-codec-and-switch-the-amplifier-supply.patch` | `97e57ce97351c5357a66637762b23111a597a0b3`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0164-clk-sunxi-ng-h616-register-cpu-pll-notifier-before-mux-notifier.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/028-0164-clk-sunxi-ng-h616-register-cpu-pll-notifier-before-mux-notifier.patch` | `d76f9c67ebaff70351ae882fa65aafef3e3fc11b`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0165-clk-sunxi-ng-h616-gate-the-plls-with-their-output-enable-bit.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/029-0165-clk-sunxi-ng-h616-gate-the-plls-with-their-output-enable-bit.patch` | `e3437f1890aa82b4cd0cb8312d028277204031b5`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0166-clk-sunxi-ng-h616-register-gpu-pll-notifier-before-mux-notifier.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/030-0166-clk-sunxi-ng-h616-register-gpu-pll-notifier-before-mux-notifier.patch` | `8027b5b58eee83d67e63a9513f0a0f305b308994`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0200-h700-update-opps.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/031-0200-h700-update-opps.patch` | `b086ce436effe96de1c8b53dc2558c2b67068a9b`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0203-sound-soc-Add-sunxi_v2-for-h616-ahub.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/032-0203-sound-soc-Add-sunxi_v2-for-h616-ahub.patch` | `28c4ee9fe0b9a29165707b70916d063b129d88f7`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0204-dts-Enable-hdmi-sound.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/033-0204-dts-Enable-hdmi-sound.patch` | `48870671d135b19cf7ab44b8007a3bb386d4b70c`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0210-h616-cpu-opp-mark-480MHz-as-suspend-opp.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/034-0210-h616-cpu-opp-mark-480MHz-as-suspend-opp.patch` | `8c6548f9a95b2942b0e584c0efe512dfc822b915`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0302-bato-input-add-input-polldev-driver.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/035-0302-bato-input-add-input-polldev-driver.patch` | `e97f4ce49d3b99f831505dcddf946c956f168a3e`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0304-bato-input-adc-keys-redirect-keycode-316-to-rocknix-joypad.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/036-0304-bato-input-adc-keys-redirect-keycode-316-to-rocknix-joypad.patch` | `6cdd6bced2d98c6ae73b4b0f130d5f7871a18727`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0305-bato-arm64-dts-sun50i-h616-add-vpu-node.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/037-0305-bato-arm64-dts-sun50i-h616-add-vpu-node.patch` | `208e01d96c2515309123987eeee25245241ccc7d`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0306-bato-drv-staging-media-sunxi-cedrus-add-H616-variant.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/038-0306-bato-drv-staging-media-sunxi-cedrus-add-H616-variant.patch` | `4782979e143b9bbdcfa2395a6ab4c8cf0eab3f12`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0307-bato-dma-sun6i-dma-add-sun50i-h616-support.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/039-0307-bato-dma-sun6i-dma-add-sun50i-h616-support.patch` | `91d3cf0dae905c79f80f21f93b421ab88de5153d`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0308-bato-media-Add-NV12-and-P010-AFBC-compressed-formats.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/040-0308-bato-media-Add-NV12-and-P010-AFBC-compressed-formats.patch` | `7f78348178d85e8ab77802442aa7506df78afc34`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0309-bato-media-cedrus-add-format-filtering-based-on-depth-and-src-format.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/041-0309-bato-media-cedrus-add-format-filtering-based-on-depth-and-src-format.patch` | `be06b596466c52f6e46788bceddf609e0d9ffd63`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0310-bato-media-cedrus-Don-t-CPU-map-source-buffers.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/042-0310-bato-media-cedrus-Don-t-CPU-map-source-buffers.patch` | `a4580ff0fb125c0c6b935ccd2f6c646eae0c2c98`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0311-bato-media-cedrus-Implement-AFBC-YUV420-formats-for-H265.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/043-0311-bato-media-cedrus-Implement-AFBC-YUV420-formats-for-H265.patch` | `b8d9ce24d13e5ca0ba0fb7fb023b10bd42fd3d94`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0312-bato-media-cedrus-Increase-H6-clock-rate.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/044-0312-bato-media-cedrus-Increase-H6-clock-rate.patch` | `1b94425c92844f4fb660c369683307eef042855c`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0313-bato-of-property-fw_devlink-Support-allwinner-sram-links.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/045-0313-bato-of-property-fw_devlink-Support-allwinner-sram-links.patch` | `10945de7141d43233a926590dde02670808e9b0f`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0314-bato-Fix-broken-allwinner-sram-dependency-on-h616-h618.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/046-0314-bato-Fix-broken-allwinner-sram-dependency-on-h616-h618.patch` | `34ae2988358585e12d9b31b8085b44edd66dc402`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0315-bato-power-supply-axp20x-battery-report-full-when-axp717-finishes-charging.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/047-0315-bato-power-supply-axp20x-battery-report-full-when-axp717-finishes-charging.patch` | `684e93b3dffe78b9f960fbc9bb1189558dc81729`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0316-bato-power-supply-axp20x-battery-set-the-axp717-termination-current.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/048-0316-bato-power-supply-axp20x-battery-set-the-axp717-termination-current.patch` | `584a2e786dd98a487a660202a31fb0d7ebba69b4`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0317-bato-power-supply-axp20x-battery-load-the-axp717-fuel-gauge-model.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/049-0317-bato-power-supply-axp20x-battery-load-the-axp717-fuel-gauge-model.patch` | `051fa06fa1638aba90bf85945280d8cd7541bbe2`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0318-bato-arm64-dts-rg35xx-2024-charge-at-the-vendor-current.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/050-0318-bato-arm64-dts-rg35xx-2024-charge-at-the-vendor-current.patch` | `26c2793cdc5611302338e0e60a2c2054ba2bdc53`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0901-dts-rg35xx-2024-fix-led-1-color.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/051-0901-dts-rg35xx-2024-fix-led-1-color.patch` | `db0a3d0186db12525b88e4356e4b37bcf6f982af`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/x86/linux_patches/3000-bato-hid-playstation-add-rapture-cypher.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/052-3000-bato-hid-playstation-add-rapture-cypher.patch` | `be61367cc9fe3eb07b6c936c1365067b810f63ce`  |
| PaperPlane | `0ea4e485c7ed91df84a8af4f9077f150ef0f0199` | `chips/h700/kernel/patches/2009-drm-panel-mipi-log-the-prepare-and-enable-times.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/053-paperplane-2009-mipi-panel-timing-logs.patch` | `b62763ca691e0bf7252b8a6911f260bb56f2c0df`  |
| PaperPlane | `0ea4e485c7ed91df84a8af4f9077f150ef0f0199` | `chips/h700/kernel/patches/2017-drm-sun4i-rgb-set-the-panel-orientation-before-registration.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/054-paperplane-2017-rgb-panel-orientation.patch` | `082910a5c98a972a15aa78e17af86b42860ff088`  |
| PaperPlane | `0ea4e485c7ed91df84a8af4f9077f150ef0f0199` | `chips/h700/kernel/patches/2023-mmc-sunxi-mmc-leave-a-power-sequence-to-the-card-scan.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream/055-paperplane-2023-mmc-pwrseq-scan.patch` | `c5a380d6c1df8ceb951db59aa5363a9632dfe99f`  |

## Archiwum kandydatów PaperPlane

Kopie zachowane do późniejszej oceny. Nie są dołączone do aktywnej serii kernela.

| Oryginalny plik | Plik NEXUS | Git blob SHA |
|---|---|---|
| `chips/h700/kernel/patches/2002-Update-sun8i_tcon_top.c.patch` | `external/board/anbernic/rg40xx-h/linux-patches/paperplane-candidates/2002-Update-sun8i_tcon_top.c.patch` | `cb165f4b2d21886e34eba40900382491b2cf59c4`  |
| `chips/h700/kernel/patches/2009-drm-panel-mipi-log-the-prepare-and-enable-times.patch` | `external/board/anbernic/rg40xx-h/linux-patches/paperplane-candidates/2009-drm-panel-mipi-log-the-prepare-and-enable-times.patch` | `b62763ca691e0bf7252b8a6911f260bb56f2c0df`  |
| `chips/h700/kernel/patches/2010-asoc-sun4i-codec-the-speaker-wait-is-50-ms.patch` | `external/board/anbernic/rg40xx-h/linux-patches/paperplane-candidates/2010-asoc-sun4i-codec-the-speaker-wait-is-50-ms.patch` | `c9d0fa53667f1652ff1625e80e1d1b18bbf6c571`  |
| `chips/h700/kernel/patches/2011-asoc-sun4i-codec-suspend-the-card-with-the-system.patch` | `external/board/anbernic/rg40xx-h/linux-patches/paperplane-candidates/2011-asoc-sun4i-codec-suspend-the-card-with-the-system.patch` | `71730f5384c39e21b65995a69696d43263c4457f`  |
| `chips/h700/kernel/patches/2012-mmc-sunxi-mmc-reset-a-controller-that-stopped-answering.patch` | `external/board/anbernic/rg40xx-h/linux-patches/paperplane-candidates/2012-mmc-sunxi-mmc-reset-a-controller-that-stopped-answering.patch` | `b9f158e3ec2f4b9a9d2cc6c671c680d43b577922`  |
| `chips/h700/kernel/patches/2013-mmc-sunxi-mmc-stock-phases-at-50-mhz-high-speed.patch` | `external/board/anbernic/rg40xx-h/linux-patches/paperplane-candidates/2013-mmc-sunxi-mmc-stock-phases-at-50-mhz-high-speed.patch` | `fea75273c4c42ba3f8b82ca01f8b99a6270bcccd`  |
| `chips/h700/kernel/patches/2017-drm-sun4i-rgb-set-the-panel-orientation-before-registration.patch` | `external/board/anbernic/rg40xx-h/linux-patches/paperplane-candidates/2017-drm-sun4i-rgb-set-the-panel-orientation-before-registration.patch` | `082910a5c98a972a15aa78e17af86b42860ff088`  |
| `chips/h700/kernel/patches/2019-drm-bridge-dw-hdmi-drop-a-stale-force-on-detect.patch` | `external/board/anbernic/rg40xx-h/linux-patches/paperplane-candidates/2019-drm-bridge-dw-hdmi-drop-a-stale-force-on-detect.patch` | `5780333a3bacd38ec5db74012e5e70e3a891836a`  |
| `chips/h700/kernel/patches/2020-asoc-sun4i-codec-speaker-amplifier-off-at-shutdown.patch` | `external/board/anbernic/rg40xx-h/linux-patches/paperplane-candidates/2020-asoc-sun4i-codec-speaker-amplifier-off-at-shutdown.patch` | `92588faca2dbb85cbcf2f0d524334a2e5fde5e35`  |
| `chips/h700/kernel/patches/2022-i2c-mv64xxx-mark-the-adapter-suspended-in-noirq-suspend.patch` | `external/board/anbernic/rg40xx-h/linux-patches/paperplane-candidates/2022-i2c-mv64xxx-mark-the-adapter-suspended-in-noirq-suspend.patch` | `370f1c5026136a7b36b4d45f539130680d0626d1`  |
| `chips/h700/kernel/patches/2023-mmc-sunxi-mmc-leave-a-power-sequence-to-the-card-scan.patch` | `external/board/anbernic/rg40xx-h/linux-patches/paperplane-candidates/2023-mmc-sunxi-mmc-leave-a-power-sequence-to-the-card-scan.patch` | `c5a380d6c1df8ceb951db59aa5363a9632dfe99f`  |
| `chips/h700/kernel/patches/2025-input-gpio-keys-read-a-held-key-again-until-it-is-released.patch` | `external/board/anbernic/rg40xx-h/linux-patches/paperplane-candidates/2025-input-gpio-keys-read-a-held-key-again-until-it-is-released.patch` | `055eaffaacd3bcb45362e52cb9d1ec98070c0465`  |
| `chips/h700/kernel/patches/2026-input-gpio-keys-rocknix-joypad-the-d-pad-as-the-left-stick.patch` | `external/board/anbernic/rg40xx-h/linux-patches/paperplane-candidates/2026-input-gpio-keys-rocknix-joypad-the-d-pad-as-the-left-stick.patch` | `e3461814aac2bdabafd17c46e78f74ee7f8f8dc4`  |

## Źródła i licencje

- Batocera: https://github.com/batocera-linux/batocera.linux — commit `9d095092efac5fcda7478e77b3becdba81a01006`.
- PaperPlane: https://github.com/PaperPlaneOS/paperplane — commit `0ea4e485c7ed91df84a8af4f9077f150ef0f0199`.
- Zachowano oryginalne nagłówki, autorstwo i komentarze. Nie przypisujemy zbiorczej licencji bez weryfikacji poszczególnych plików. Przed dystrybucją trzeba zachować licencje i wymagane notices/copyright notices.
- Kopie w `upstream/`, `paperplane-candidates/` i `upstream-batocera-1to1/` są materiałem źródłowym. Adaptacje NEXUS są przechowywane oddzielnie.

## Kontrola zgodności

- Aktywne pliki: 55; dokładne kopie upstream: 53; adaptacje NEXUS: 2 (PWM backlight i Kconfig panelu MIPI); niezgodności niezamierzone: 0.
- Archiwalne pliki PaperPlane: 13; zgodne Git blob SHA: 13; niezgodności: 0.
- Status kompilacji i testów sprzętowych jest prowadzony osobno w `UPSTREAM_COMPONENTS_LOG.md`.

## U-Boot H700 / DRAM / panel / A-B boot

NEXUS przechowuje poniższe pliki jako dokładne kopie upstream (Git blob SHA źródła i kopii są identyczne).

| Projekt | Commit źródłowy | Oryginalny plik | Plik NEXUS | Git blob SHA |
|---|---|---|---|---|
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `package/batocera/boot/uboot-anbernic-h700/0001-Update-dram_sun50i_h616.c.patch` | `external/package/nexus-uboot-h700/0001-Update-dram_sun50i_h616.c.patch` | `4647d9f7ceeef776ce94583facb3614947e3cd69`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `package/batocera/boot/uboot-anbernic-h700/0002-sunxi-axp717-charge-only-boot.patch` | `external/package/nexus-uboot-h700/0002-sunxi-axp717-charge-only-boot.patch` | `1c5c1871910c10afb0abcc6e2abcd851100d5e63`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `package/batocera/boot/uboot-anbernic-h700/0003-tf-a-allwinner-h616-psci-system-suspend.patch` | `external/package/nexus-uboot-h700/0003-tf-a-allwinner-h616-psci-system-suspend.patch` | `3781e4ad468b21901db89d441cc0f57bc872f708`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `package/batocera/boot/uboot-anbernic-h700/0004-suspend-stub-build-against-u-boot-2026.04.patch` | `external/package/nexus-uboot-h700/0004-suspend-stub-build-against-u-boot-2026.04.patch` | `da63de4cadbcc594180946ae6da5a8c20c445448`  |
| PaperPlane | `0ea4e485c7ed91df84a8af4f9077f150ef0f0199` | `chips/h700/loader/patches/2013-h616-memory-type-from-strap.patch` | `external/package/nexus-uboot-h700/2013-h616-memory-type-from-strap.patch` | `552eb7ac6f977ae82920995296665bd61e52c803`  |
| PaperPlane | `0ea4e485c7ed91df84a8af4f9077f150ef0f0199` | `chips/h700/loader/patches/2014-h700-panel-revision-from-pe6-volume-down-swaps.patch` | `external/package/nexus-uboot-h700/2014-h700-panel-revision-from-pe6-volume-down-swaps.patch` | `6b57b7a489ec53f7bb008cc070c2637ce59c55c2`  |
| PaperPlane | `0ea4e485c7ed91df84a8af4f9077f150ef0f0199` | `chips/h700/loader/patches/2015-ppslot-boot-control-command.patch` | `external/package/nexus-uboot-h700/2015-ppslot-boot-control-command.patch` | `4c6da9e0e33a718392c22ca082cb9ca6c79e034b`  |
| PaperPlane | `0ea4e485c7ed91df84a8af4f9077f150ef0f0199` | `packages/u-boot-sunxi/configs/anbernic_rg35xx_h700_lpddr3_defconfig` | `external/package/nexus-uboot-h700/anbernic_rg35xx_h700_lpddr3_defconfig` | `fc2cecaf5b4385e2580e859c4aa43932d0d732e6`  |
| PaperPlane | `0ea4e485c7ed91df84a8af4f9077f150ef0f0199` | `packages/u-boot-sunxi/configs/anbernic_rg35xx_h700_lpddr4_defconfig` | `external/package/nexus-uboot-h700/anbernic_rg35xx_h700_lpddr4_defconfig` | `4165029846f73f41fb89a8c39e4a104b3c17d625`  |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `package/batocera/boot/uboot-anbernic-h700/sun50i-h700-anbernic-rg35xx-2024-ddr3.dts` | `external/package/nexus-uboot-h700/sun50i-h700-anbernic-rg35xx-2024-ddr3.dts` | `b6a9e5c744c8115c54ca7262acc9ea5893019b47`  |

Pozostałe pliki w `external/package/nexus-uboot-h700/` (m.in. `nexus-uboot-h700.mk`, `boot.cmd`, `nexus-h700.fragment`, `tf-a/0002-allwinner-h616-psci-system-suspend.patch`) są adaptacjami NEXUS, a nie kopią 1:1. Receptura NEXUS buduje obecnie U-Boot v2026.01; upstreamowa receptura Batocera w przypiętym commicie używa v2026.04. Ta różnica jest otwartym punktem weryfikacji CI i nie może zostać pominięta.

## Adaptacja HDMI/LCD dla dokładnego źródła Linux 7.3.5

| Projekt | Commit źródłowy | Oryginalny plik | Plik NEXUS | Git blob SHA źródła |
|---|---|---|---|---|
| ROCKNIX | `74962532e9c9a92e47e7fa1d27a01b6d2ec5bd3e` | `projects/ROCKNIX/devices/H700/patches/linux/0002-rg35xx-enable-HDMI-LCD.patch` | `external/board/anbernic/rg40xx-h/linux-patches/0002-rg35xx-enable-HDMI-LCD.patch` | `a90cf21ed6d4878f348d61b73e78da49b8ab6637` |
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0002-rg35xx-enable-HDMI-LCD.patch` | to samo źródło upstream | `a90cf21ed6d4878f348d61b73e78da49b8ab6637` |

Aktywny plik NEXUS jest adaptacją, nie kopią 1:1: hunk 14 został dopasowany do kontekstu `sun8i_mixer.c` z Linux 7.3.5. Oryginalny plik źródłowy pozostaje zachowany bez zmian w `upstream-batocera-1to1/` (import z wcześniejszego commita Batocera). Nowy Git blob SHA adaptacji: `556a87b7281c6639b5f4ef559f8d7123b6a600e5`.

## RetroArch H700 / KMSDRM patchset

29 patchy z Batocera są kopiami 1:1 i są wskazane przez recepturę RetroArch NEXUS. Wszystkie 29 Git blob SHA kopii są identyczne z przypiętym źródłem.

| Oryginalny plik Batocera | Plik NEXUS | Git blob SHA |
|---|---|---|
| `package/batocera/emulators/retroarch/retroarch/000-input_sort_devices.patch` | `external/package/nexus-retroarch/upstream/001-000-input_sort_devices.patch` | `dde907719375959cf0b47f2bde77726d190b9b5a` |
| `package/batocera/emulators/retroarch/retroarch/001-avoid_x11.patch` | `external/package/nexus-retroarch/upstream/002-001-avoid_x11.patch` | `243a0e019f719b0f2ce51c3928d2916c6a08098c` |
| `package/batocera/emulators/retroarch/retroarch/002-fix_configure.patch` | `external/package/nexus-retroarch/upstream/003-002-fix_configure.patch` | `b8c14393bc06b2bde6ecfe01fe023d1abece819f` |
| `package/batocera/emulators/retroarch/retroarch/003-coreinfos.patch` | `external/package/nexus-retroarch/upstream/004-003-coreinfos.patch` | `4bcf6ceedecd5e24758a344e7fd374951a7e06c7` |
| `package/batocera/emulators/retroarch/retroarch/004-cheevos-sounds.patch` | `external/package/nexus-retroarch/upstream/005-004-cheevos-sounds.patch` | `f268e5e20de7aa525fa46713e860a7d10f307494` |
| `package/batocera/emulators/retroarch/retroarch/005-extend-udev-buttons.patch` | `external/package/nexus-retroarch/upstream/006-005-extend-udev-buttons.patch` | `9f1ca956d734a63053a7f9fbb7c12002f2ee244b` |
| `package/batocera/emulators/retroarch/retroarch/006-drm-conn.patch` | `external/package/nexus-retroarch/upstream/007-006-drm-conn.patch` | `646da3af842db8bc958ae49099d3f053841554a0` |
| `package/batocera/emulators/retroarch/retroarch/007-drm-libgo-resolution.patch` | `external/package/nexus-retroarch/upstream/008-007-drm-libgo-resolution.patch` | `01c353c4f44dfce601489c8ff0ac2bca523f0f1f` |
| `package/batocera/emulators/retroarch/retroarch/008-drm-resolution.patch` | `external/package/nexus-retroarch/upstream/009-008-drm-resolution.patch` | `369b26729e0da9c8c7aabd7e9473062f21a73226` |
| `package/batocera/emulators/retroarch/retroarch/009-disable-drm-resolution-adaptation.patch` | `external/package/nexus-retroarch/upstream/010-009-disable-drm-resolution-adaptation.patch` | `d606f18d6d4a7a796d1e0cca8c82582fbeef9bbb` |
| `package/batocera/emulators/retroarch/retroarch/010-pad-lots-buttons.patch` | `external/package/nexus-retroarch/upstream/011-010-pad-lots-buttons.patch` | `e8398fcac03b9ed5ab3c990c8d1c71ee3b6cedea` |
| `package/batocera/emulators/retroarch/retroarch/011-include_rga.patch` | `external/package/nexus-retroarch/upstream/012-011-include_rga.patch` | `c1e5485d3d7e315599ad658cc1281d1f5effd07e` |
| `package/batocera/emulators/retroarch/retroarch/012-cheevos-screenshot-filename.patch` | `external/package/nexus-retroarch/upstream/013-012-cheevos-screenshot-filename.patch` | `6b8434984ff6936179919fbc875328dc9bd4e1e0` |
| `package/batocera/emulators/retroarch/retroarch/013-remapcommon.patch` | `external/package/nexus-retroarch/upstream/014-013-remapcommon.patch` | `b11bd612c256cd5768c0d54c55edeaac719078fd` |
| `package/batocera/emulators/retroarch/retroarch/014-input_sort_devices.patch` | `external/package/nexus-retroarch/upstream/015-014-input_sort_devices.patch` | `34670dddb23f07d0bc7adf85a5631ca111f0dc54` |
| `package/batocera/emulators/retroarch/retroarch/015-mousebuttons.patch` | `external/package/nexus-retroarch/upstream/016-015-mousebuttons.patch` | `a9dc37aa7e0f29a529cd6f2ef92a07575b069d26` |
| `package/batocera/emulators/retroarch/retroarch/016-mouse-can-have-key.patch` | `external/package/nexus-retroarch/upstream/017-016-mouse-can-have-key.patch` | `c2e0967b60f53dd0abb5366e718042f650eb4fb9` |
| `package/batocera/emulators/retroarch/retroarch/018-disable-draw-splash-screen.patch` | `external/package/nexus-retroarch/upstream/018-018-disable-draw-splash-screen.patch` | `c6343a57d69bd6dd2d2197a1213339970a056cf1` |
| `package/batocera/emulators/retroarch/retroarch/019-disable-wayland-events-by-wayland.patch` | `external/package/nexus-retroarch/upstream/019-019-disable-wayland-events-by-wayland.patch` | `e96b41c95a2f15ef261147f36112186489035be0` |
| `package/batocera/emulators/retroarch/retroarch/020-disable-gamemode.patch` | `external/package/nexus-retroarch/upstream/020-020-disable-gamemode.patch` | `7245b02a4f6382d0d1ec14fb60361303a174d147` |
| `package/batocera/emulators/retroarch/retroarch/021-switchres-kmsdrm-relax.patch` | `external/package/nexus-retroarch/upstream/021-021-switchres-kmsdrm-relax.patch` | `5d636e718d9b867d05aea2eabde69d2ffb65cf1a` |
| `package/batocera/emulators/retroarch/retroarch/022-achievementcall.patch` | `external/package/nexus-retroarch/upstream/022-022-achievementcall.patch` | `1d94a25babdee5976160790e276f56395196bdb5` |
| `package/batocera/emulators/retroarch/retroarch/023-change-dot-config-path-to-configs.patch` | `external/package/nexus-retroarch/upstream/023-023-change-dot-config-path-to-configs.patch` | `23ea59bd51f7aa6baa7986c03f5bfb6ec06fb40d` |
| `package/batocera/emulators/retroarch/retroarch/024-homogen-entry-savestatepath.patch` | `external/package/nexus-retroarch/upstream/024-024-homogen-entry-savestatepath.patch` | `2d69c6ac9cd0e5d190f83fbbe011aa0ac1637ec6` |
| `package/batocera/emulators/retroarch/retroarch/025-fix-glslang-linking.patch` | `external/package/nexus-retroarch/upstream/025-025-fix-glslang-linking.patch` | `8a59887387f4497314acd1f113e70c10c0521f3d` |
| `package/batocera/emulators/retroarch/retroarch/026-fix-gl-common-include.patch` | `external/package/nexus-retroarch/upstream/026-026-fix-gl-common-include.patch` | `0e4bbdbbee584ebf1587d57668b5b03f2c910a06` |
| `package/batocera/emulators/retroarch/retroarch/027-udev-pedals-full-travel.patch` | `external/package/nexus-retroarch/upstream/027-027-udev-pedals-full-travel.patch` | `3c59d01d8db582ec0d43dfb8d713260a022714a2` |
| `package/batocera/emulators/retroarch/retroarch/028-udev-trigger-axis-index.patch` | `external/package/nexus-retroarch/upstream/028-028-udev-trigger-axis-index.patch` | `c9483229c8260045d984a08794f2dfe6c1c8b107` |
| `package/batocera/emulators/retroarch/retroarch/029-ffmpeg-9-supported-config.patch` | `external/package/nexus-retroarch/upstream/029-029-ffmpeg-9-supported-config.patch` | `eabc0f2b51423017198420441c80210d7f7fe60f` |

Źródło: `batocera-linux/batocera.linux`, commit `9d095092efac5fcda7478e77b3becdba81a01006`. Receptura RetroArch NEXUS wskazuje upstream RetroArch commit `4b74434a30c534c763b60ba4cc16f6a94a611c5f` (GPL-3.0+). NEXUS dodaje osobną lokalną poprawkę ograniczającą sieciowy interfejs poleceń do 127.0.0.1.

## Zachowane oryginały 1:1 w archiwum Batocera

| Projekt | Commit źródłowy | Oryginalny plik | Plik NEXUS | Git blob SHA |
|---|---|---|---|---|
| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0010-rg35xx-enable-pwm-backlight.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream-batocera-1to1/0010-rg35xx-enable-pwm-backlight.patch` | `f235dfe764345c32c6e9e3101d20382c4babb7de` |

Oryginał 1:1 jest zachowany oddzielnie. Aktywna wersja w `upstream/` zawiera wyłącznie adaptację kontekstu kolejności DTS opisaną we wpisie 009.

Aktualny blob SHA aktywnej adaptacji PWM po korekcie liczników hunku: `476cd03b7393d7b7f69ddba1e6b1d4e6991ff55c`. Oryginał 1:1 w archiwum pozostaje `f235dfe764345c32c6e9e3101d20382c4babb7de`.

| Batocera | `9d095092efac5fcda7478e77b3becdba81a01006` | `board/batocera/allwinner/h700/linux_patches/0110-v2_20250226_kikuchan98_drm_panel_add_generic_mipi_panel_driver.patch` | `external/board/anbernic/rg40xx-h/linux-patches/upstream-batocera-1to1/0110-v2_20250226_kikuchan98_drm_panel_add_generic_mipi_panel_driver.patch` | `a76533697f1d3d70b8e21e5e2d34b02a0c23cacf` |

## ROCKNIX RG40XX H DTS — zachowane oryginały 1:1

Źródło: ROCKNIX commit `74962532e9c9a92e47e7fa1d27a01b6d2ec5bd3e`. Oba pliki są archiwalne i nie nadpisują aktywnych DTS NEXUS.

| Oryginalny plik ROCKNIX | Plik NEXUS | Git blob SHA |
|---|---|---|
| `projects/ROCKNIX/devices/H700/linux/dts/allwinner/sun50i-h700-anbernic-rg40xx-h.dts` | `external/board/anbernic/rg40xx-h/dts/upstream-rocknix-1to1/sun50i-h700-anbernic-rg40xx-h.dts` | `a34b784ac37f2c1d37540d114740d6cf52d53fbd` |
| `projects/ROCKNIX/devices/H700/linux/dts/allwinner/sun50i-h700-anbernic-rg40xx-h-v2-panel.dts` | `external/board/anbernic/rg40xx-h/dts/upstream-rocknix-1to1/sun50i-h700-anbernic-rg40xx-h-v2-panel.dts` | `36c87d48eed20596939abcb37b6173fdca39055e` |
