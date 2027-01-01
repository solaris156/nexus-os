#!/bin/sh
set -eu

required="
README.md
docs/LOCALIZATION.md
scripts/test-polish-locale.py
scripts/test-battery-display.py
external/package/nexus-base/nexus-locale.sh
configs/repositories.json
configs/software-matrix.json
docs/REPOSITORIES.md
docs/SOFTWARE_MATRIX.md
Makefile
external/external.desc
external/Config.in
external/external.mk
external/configs/nexus_rg40xx_h_defconfig
external/board/anbernic/rg40xx-h/dts/allwinner/sun50i-h700-anbernic-rg40xx-h.dts
external/board/anbernic/rg40xx-h/dts/allwinner/sun50i-h700-anbernic-rg40xx-h-v2-panel.dts
external/board/anbernic/rg40xx-h/genimage.cfg
external/package/nexus-base/Config.in
external/package/nexus-app-manager/Config.in
external/package/nexus-app-manager/nexus-app-manager.mk
external/package/nexus-app-manager/LICENSE
external/package/nexus-app-manager/src/nexus-apps
external/package/nexus-app-manager/src/nexus-ports
external/package/nexus-portmaster/Config.in
external/package/nexus-portmaster/nexus-portmaster.mk
external/package/nexus-portmaster/nexus-portmaster.hash
external/package/nexus-portmaster/LICENSE
external/package/nexus-portmaster/S03nexus-portmaster
external/package/nexus-portmaster/nexus-portmaster
external/package/nexus-app-manager/src/main.cpp
external/package/nexus-app-manager/src/CMakeLists.txt
scripts/test-nexus-app-manager.py
scripts/test-nexus-portmaster.py
scripts/make-nexus-package.py
docs/APP_MANAGER.md
repository/index.json
external/package/nexus-base/nexus-base.mk
external/package/nexus-base/src/nexus-diagnostics
external/package/nexus-uboot-h700/Config.in
external/package/nexus-uboot-h700/nexus-uboot-h700.mk
external/package/nexus-uboot-h700/boot.cmd
external/package/nexus-bootctl/Config.in
external/package/nexus-bootctl/nexus-bootctl.mk
external/package/nexus-bootctl/src/ppbootctl.c
external/package/nexus-bootctl/src/ppbc.h
external/package/nexus-bootctl/src/LICENSE
external/package/nexus-ab-boot-files/Config.in
external/package/nexus-ab-boot-files/nexus-ab-boot-files.mk
external/package/nexus-ab-boot-files/src/README.md
external/package/nexus-uboot-h700/nexus-h700.fragment
external/package/nexus-uboot-h700/tf-a/0002-allwinner-h616-psci-system-suspend.patch
external/package/nexus-uboot-h700/0001-Update-dram_sun50i_h616.c.patch
external/package/nexus-uboot-h700/0002-sunxi-axp717-charge-only-boot.patch
external/package/nexus-uboot-h700/2013-h616-memory-type-from-strap.patch
external/package/nexus-uboot-h700/2014-h700-panel-revision-from-pe6-volume-down-swaps.patch
external/package/nexus-uboot-h700/2015-ppslot-boot-control-command.patch
external/package/nexus-base/nexus-suspend
external/package/nexus-base/nexus-update
external/package/nexus-base/nexus-bluetooth
external/package/nexus-base/S50nexus-bluetooth
external/package/nexus-base/nexus-game-switcher
external/package/nexus-base/nexus-led
external/package/nexus-base/nexus-panel-swap
scripts/test-nexus-ota.py
scripts/test-nexus-platform-features.py
external/package/nexus-launcher/Config.in
external/package/nexus-launcher/nexus-launcher.mk
external/package/nexus-launcher/src/main.cpp
external/package/nexus-launcher/src/CMakeLists.txt
external/package/nexus-launcher/src/sd2-folders.conf
external/package/nexus-retroarch/Config.in
external/package/nexus-retroarch/nexus-retroarch.mk
external/package/nexus-retroarch/retroarch.cfg
external/package/nexus-retroarch/030-nci-bind-loopback.patch
external/package/nexus-retroarch/upstream/README.md
external/package/nexus-retroarch/nexus-retroarch.hash
external/package/nexus-libretro-gambatte/Config.in
external/package/nexus-libretro-gambatte/nexus-libretro-gambatte.mk
external/package/nexus-libretro-fceumm/Config.in
external/package/nexus-libretro-fceumm/nexus-libretro-fceumm.mk
external/package/nexus-libretro-mgba/Config.in
external/package/nexus-libretro-mgba/nexus-libretro-mgba.mk
external/board/anbernic/rg40xx-h/linux-sun50i-h700.config
external/board/anbernic/rg40xx-h/linux-defconfig-fragment.config
external/board/anbernic/rg40xx-h/linux-patches/upstream/README.md
external/package/nexus-panel-firmware/Config.in
external/package/nexus-panel-firmware/nexus-panel-firmware.mk
external/package/nexus-panel-firmware/src/LICENSE
external/package/nexus-panel-firmware/src/README.md
external/package/nexus-panel-firmware/src/make_panel_h700.py
external/package/nexus-panel-firmware/src/panels/anbernic,rg40xx-panel.json
external/package/nexus-panel-firmware/src/panels/anbernic,rg40xx-v2-panel.json
scripts/test-rg40xxh-panels.py
scripts/install-kernel-panel-firmware.py
scripts/test-nexus-sd2.py
scripts/test-nexus-performance.py
scripts/test-nexus-syncthing.py
docs/RG40XXH_PAPERPLANE_PORT.md
external/package/nexus-base/S02nexus-data
external/package/nexus-base/S40nexus-wifi
external/package/nexus-base/S03nexus-sd2
external/package/nexus-base/nexus-sd2
external/package/nexus-base/nexus-performance
external/package/nexus-base/nexus-wifi
scripts/build-rootfs.sh
scripts/make-sd-images.sh
docs/HARDWARE_STACK.md
docs/KERNEL_PATCHES.md
docs/UPSTREAM_INTEGRATION.md
docs/CORES.md
docs/LAUNCHER.md
docs/NETWORK_AUDIO.md
docs/VM_SETUP.md
.github/workflows/buildroot-rootfs.yml
"

missing=0
for path in $required; do
  if [ -f "$path" ]; then
    printf "OK   %s\n" "$path"
  else
    printf "MISS %s\n" "$path"
    missing=1
  fi
done

if [ "$missing" -ne 0 ]; then
  echo "Repository validation failed."
  exit 1
fi

if command -v bash >/dev/null 2>&1; then
  bash -n scripts/build-rootfs.sh
  bash -n scripts/make-sd-images.sh
fi
sh -n scripts/check-host.sh
sh -n scripts/validate-tree.sh
sh -n external/package/nexus-base/src/nexus-diagnostics
sh -n external/package/nexus-retroarch/nexus-retroarch-graphics-info
sh -n external/package/nexus-base/S02nexus-data
sh -n external/package/nexus-portmaster/S03nexus-portmaster
sh -n external/package/nexus-portmaster/nexus-portmaster
sh -n external/package/nexus-base/S40nexus-wifi
sh -n external/package/nexus-base/S03nexus-sd2
sh -n external/package/nexus-base/nexus-sd2
sh -n external/package/nexus-base/nexus-performance
sh -n external/package/nexus-base/nexus-suspend
sh -n external/package/nexus-base/nexus-update
sh -n external/package/nexus-base/nexus-bluetooth
sh -n external/package/nexus-base/S50nexus-bluetooth
sh -n external/package/nexus-base/nexus-game-switcher
sh -n external/package/nexus-base/nexus-led
sh -n external/package/nexus-base/nexus-panel-swap
sh -n external/package/nexus-syncthing/nexus-syncthing
sh -n external/package/nexus-base/nexus-wifi
sh -n external/package/nexus-base/nexus-locale.sh
sh -n external/package/nexus-launcher/S99nexus-launcher
python3 -m py_compile scripts/test-buildroot-package-install.py scripts/test-battery-display.py scripts/test-polish-locale.py scripts/validate-repositories.py scripts/test-nexus-app-manager.py scripts/test-nexus-portmaster.py scripts/make-nexus-package.py scripts/test-rg40xxh-panels.py scripts/install-kernel-panel-firmware.py scripts/test-nexus-sd2.py scripts/test-nexus-performance.py scripts/test-nexus-syncthing.py scripts/test-nexus-ota.py scripts/test-nexus-platform-features.py external/package/nexus-app-manager/src/nexus-apps external/package/nexus-app-manager/src/nexus-ports
python3 scripts/test-nexus-app-manager.py
python3 scripts/test-polish-locale.py
python3 scripts/test-battery-display.py
python3 scripts/test-nexus-portmaster.py
python3 scripts/test-buildroot-package-install.py
python3 scripts/test-rg40xxh-panels.py
python3 scripts/test-nexus-sd2.py
python3 scripts/test-nexus-performance.py
python3 scripts/test-nexus-syncthing.py
python3 scripts/test-nexus-ota.py
python3 scripts/test-nexus-platform-features.py

echo "Repository structure and shell syntax look valid."
echo "This does not prove that the images boot on physical RG40XX H hardware."
