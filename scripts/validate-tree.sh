#!/bin/sh
set -eu

required="
README.md
Makefile
external/external.desc
external/Config.in
external/external.mk
external/configs/nexus_rg40xx_h_defconfig
external/board/anbernic/rg40xx-h/genimage.cfg
external/board/anbernic/rg40xx-h/linux-sun50i-h700.config
external/board/anbernic/rg40xx-h/linux-defconfig-fragment.config
external/board/anbernic/rg40xx-h/dts/allwinner/sun50i-h700-anbernic-rg40xx-h.dts
external/board/anbernic/rg40xx-h/dts/allwinner/sun50i-h700-anbernic-rg40xx-h-v2-panel.dts
external/package/nexus-aria2/Config.in
external/package/nexus-aria2/nexus-aria2.mk
external/package/nexus-aria2/nexus-aria2.hash
external/package/nexus-syncthing/Config.in
external/package/nexus-syncthing/nexus-syncthing.mk
external/package/nexus-syncthing/nexus-syncthing.hash
external/package/nexus-filebrowser/Config.in
external/package/nexus-filebrowser/nexus-filebrowser.mk
external/package/nexus-filebrowser/nexus-filebrowser.hash
external/package/nexus-rclone/Config.in
external/package/nexus-rclone/nexus-rclone.mk
external/package/nexus-rclone/nexus-rclone.hash
external/package/nexus-ytdlp/Config.in
external/package/nexus-ytdlp/nexus-ytdlp.mk
external/package/nexus-ytdlp/nexus-ytdlp.hash
external/package/nexus-uboot-h700/Config.in
external/package/nexus-uboot-h700/nexus-uboot-h700.mk
external/package/nexus-base/Config.in
external/package/nexus-base/nexus-base.mk
scripts/build-rootfs.sh
scripts/preflight-build.sh
scripts/make-sd-images.sh
scripts/check-host.sh
scripts/validate-repositories.py
scripts/test-polish-locale.py
scripts/test-battery-display.py
scripts/test-nexus-app-manager.py
scripts/test-nexus-portmaster.py
docs/DEVELOPMENT_HOST.md
docs/KERNEL_PATCHES.md
docs/DEVICE_TREE_PROVENANCE.md
docs/HARDWARE_AUDIT.md
configs/repositories.json
configs/software-matrix.json
.github/workflows/validate.yml
.github/workflows/buildroot-rootfs.yml
.github/workflows/buildroot-config-check.yml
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

for symbol in \
  BR2_PACKAGE_NEXUS_SYNCTHING \
  BR2_PACKAGE_NEXUS_FILEBROWSER \
  BR2_PACKAGE_NEXUS_RCLONE \
  BR2_PACKAGE_NEXUS_YTDLP \
  BR2_PACKAGE_NEXUS_ARIA2; do
  grep -qx "${symbol}=y" external/configs/nexus_rg40xx_h_defconfig || {
    echo "MISS enabled package selection: ${symbol}" >&2
    exit 1
  }
done

if grep -Eq '0154-rocknix-dt-id|0159-arm64-dts-rg35xx-2024-keep-the-second-sd-card-powered|0162-pinctrl-sunxi-release-the-lcd0-pads-while-the-panel-is-off' external/configs/nexus_rg40xx_h_defconfig; then
  echo "Known non-applicable kernel patch found in active defconfig." >&2
  exit 1
fi

grep -qx 'sha256 60a420ad7085eb616cb6e2bdf0a7206d68ff3d37fb5a956dc44242eb2f79b66b aria2-1.37.0.tar.xz' external/package/nexus-aria2/nexus-aria2.hash

if command -v bash >/dev/null 2>&1; then
  bash -n scripts/build-rootfs.sh
  bash -n scripts/preflight-build.sh
  bash -n scripts/make-sd-images.sh
fi

sh -n scripts/check-host.sh
sh -n scripts/validate-tree.sh
sh -n external/package/nexus-base/src/nexus-diagnostics
sh -n external/package/nexus-base/S02nexus-data
sh -n external/package/nexus-portmaster/S03nexus-portmaster
sh -n external/package/nexus-portmaster/nexus-portmaster
sh -n external/package/nexus-base/S40nexus-wifi
sh -n external/package/nexus-base/nexus-wifi
sh -n external/package/nexus-base/nexus-locale.sh
sh -n external/package/nexus-launcher/S99nexus-launcher

python3 -m py_compile scripts/test-battery-display.py scripts/test-polish-locale.py scripts/validate-repositories.py scripts/test-nexus-app-manager.py scripts/test-nexus-portmaster.py scripts/make-nexus-package.py external/package/nexus-app-manager/src/nexus-apps external/package/nexus-app-manager/src/nexus-ports
python3 scripts/validate-repositories.py
python3 scripts/test-nexus-app-manager.py
python3 scripts/test-polish-locale.py
python3 scripts/test-battery-display.py
python3 scripts/test-nexus-portmaster.py

echo "Repository structure, package selections, checksums and script syntax look valid."
echo "This does not prove that the images boot on physical RG40XX H hardware."
