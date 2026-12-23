#!/bin/sh
set -eu

required="
README.md
Makefile
external/external.desc
external/Config.in
external/external.mk
external/configs/nexus_rg40xx_h_defconfig
external/board/anbernic/rg40xx-h/linux.fragment
external/board/anbernic/rg40xx-h/dts/allwinner/sun50i-h700-anbernic-rg40xx-h.dts
external/board/anbernic/rg40xx-h/dts/allwinner/sun50i-h700-anbernic-rg40xx-h-v2-panel.dts
external/package/nexus-base/Config.in
external/package/nexus-base/nexus-base.mk
external/package/nexus-base/src/nexus-diagnostics
scripts/build-rootfs.sh
docs/HARDWARE_STACK.md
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
fi
sh -n scripts/check-host.sh
sh -n scripts/validate-tree.sh
sh -n external/package/nexus-base/src/nexus-diagnostics

echo "Repository structure and shell syntax look valid."
echo "This does not prove that the kernel builds or the device boots."
