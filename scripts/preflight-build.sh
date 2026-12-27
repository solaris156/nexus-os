#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILDROOT_VERSION="${BUILDROOT_VERSION:-2026.11}"
WORK_DIR="${NEXUS_WORKDIR:-$HOME/nexus-work}"
SRC_DIR="$WORK_DIR/src/buildroot-$BUILDROOT_VERSION"
OUT_DIR="$WORK_DIR/output/nexus-$BUILDROOT_VERSION"
DL_DIR="$WORK_DIR/dl"
DEFCONFIG="nexus_rg40xx_h_defconfig"

fail() {
  echo "PREFLIGHT ERROR: $*" >&2
  exit 1
}

for cmd in git make grep sed wc; do
  command -v "$cmd" >/dev/null 2>&1 || fail "Missing required command: $cmd"
done

mkdir -p "$WORK_DIR/src" "$WORK_DIR/output" "$DL_DIR"

if [[ ! -d "$SRC_DIR/.git" ]]; then
  echo "Cloning Buildroot $BUILDROOT_VERSION..."
  git clone --depth 1 --branch "$BUILDROOT_VERSION" \
    https://gitlab.com/buildroot.org/buildroot.git "$SRC_DIR"
fi

actual_version="$(git -C "$SRC_DIR" describe --tags --exact-match 2>/dev/null || true)"
[[ "$actual_version" == "$BUILDROOT_VERSION" ]] || fail \
  "Expected Buildroot tag $BUILDROOT_VERSION in $SRC_DIR; found '${actual_version:-non-tagged checkout}'. Refusing to switch an existing source tree."

[[ -f "$ROOT_DIR/external/external.desc" ]] || fail "Missing external/external.desc"
[[ -f "$ROOT_DIR/external/configs/$DEFCONFIG" ]] || fail "Missing external defconfig"
[[ -f "$ROOT_DIR/external/board/anbernic/rg40xx-h/linux-sun50i-h700.config" ]] || fail "Missing H700 kernel config"
[[ -f "$ROOT_DIR/external/board/anbernic/rg40xx-h/genimage.cfg" ]] || fail "Missing genimage config"

PATCH_COUNT="$(grep -o 'https://raw.githubusercontent.com/' "$ROOT_DIR/external/configs/$DEFCONFIG" | wc -l | tr -d ' ')"
[[ "$PATCH_COUNT" == "48" ]] || fail "Expected 48 pinned kernel patch URLs after excluding known non-applicable patches; found $PATCH_COUNT"

for bad in 0154-rocknix-dt-id 0159-arm64-dts-rg35xx-2024-keep-the-second-sd-card-powered 0162-pinctrl-sunxi-release-the-lcd0-pads-while-the-panel-is-off; do
  if grep -q "$bad" "$ROOT_DIR/external/configs/$DEFCONFIG"; then
    fail "Known non-applicable patch remains in defconfig: $bad"
  fi
done

grep -q '^sha256 60a420ad7085eb616cb6e2bdf0a7206d68ff3d37fb5a956dc44242eb2f79b66b aria2-1.37.0.tar.xz$' \
  "$ROOT_DIR/external/package/nexus-aria2/nexus-aria2.hash" || fail "aria2 source archive checksum is missing"

echo "Generating Buildroot configuration..."
make -C "$SRC_DIR" O="$OUT_DIR" \
  BR2_EXTERNAL="$ROOT_DIR/external" \
  BR2_DL_DIR="$DL_DIR" \
  "$DEFCONFIG"

make -C "$SRC_DIR" O="$OUT_DIR" \
  BR2_EXTERNAL="$ROOT_DIR/external" \
  BR2_DL_DIR="$DL_DIR" \
  olddefconfig

CONFIG="$OUT_DIR/.config"
[[ -s "$CONFIG" ]] || fail "Buildroot did not create $CONFIG"

required=(
  BR2_aarch64
  BR2_LINUX_KERNEL
  BR2_PACKAGE_NEXUS_BASE
  BR2_PACKAGE_NEXUS_UBOOT_H700
  BR2_PACKAGE_NEXUS_SYNCTHING
  BR2_PACKAGE_NEXUS_FILEBROWSER
  BR2_PACKAGE_NEXUS_RCLONE
  BR2_PACKAGE_NEXUS_YTDLP
  BR2_PACKAGE_NEXUS_ARIA2
  BR2_PACKAGE_WPA_SUPPLICANT
  BR2_PACKAGE_WPA_SUPPLICANT_CLI
  BR2_PACKAGE_LINUX_FIRMWARE
  BR2_PACKAGE_LINUX_FIRMWARE_RTL_RTW88
  BR2_PACKAGE_LINUX_FIRMWARE_RTL_88XX_BT
  BR2_PACKAGE_BLUEZ5_UTILS
  BR2_PACKAGE_OPENSSH_SERVER
  BR2_PACKAGE_PARTED
  BR2_PACKAGE_E2FSPROGS
  BR2_PACKAGE_E2FSPROGS_RESIZE2FS
)
for symbol in "${required[@]}"; do
  grep -qx "$symbol=y" "$CONFIG" || fail "$symbol is not enabled in the resolved Buildroot configuration"
done

grep -qx 'BR2_LINUX_KERNEL_CUSTOM_VERSION_VALUE="7.3.5"' "$CONFIG" || fail "Linux 7.3.5 is not selected"
grep -qx 'BR2_TARGET_ROOTFS_EXT2_SIZE="1024M"' "$CONFIG" || fail "Expected 1024M root filesystem sizing"

echo
echo "PREFLIGHT PASS"
echo "Buildroot: $actual_version"
echo "Kernel: Linux 7.3.5"
echo "Pinned kernel patch URLs: $PATCH_COUNT"
echo "Enabled packages: Syncthing, File Browser, rclone, yt-dlp, aria2, Wi-Fi, Bluetooth, SSH and userdata resize"
echo "Build output: $OUT_DIR"
echo "No kernel, rootfs, bootloader or SD image has been compiled."
