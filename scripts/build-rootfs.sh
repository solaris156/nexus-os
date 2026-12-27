#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILDROOT_VERSION="${BUILDROOT_VERSION:-2026.11}"
WORK_DIR="${NEXUS_WORKDIR:-$HOME/nexus-work}"
SRC_DIR="$WORK_DIR/src/buildroot-$BUILDROOT_VERSION"
OUT_DIR="$WORK_DIR/output/nexus-$BUILDROOT_VERSION"
DL_DIR="$WORK_DIR/dl"
JOBS="${JOBS:-2}"

if ! command -v git >/dev/null 2>&1 || ! command -v make >/dev/null 2>&1; then
  echo "Missing required tools: git and make." >&2
  exit 1
fi

mkdir -p "$WORK_DIR/src" "$WORK_DIR/output" "$DL_DIR"

if [ ! -d "$SRC_DIR/.git" ]; then
  git clone --depth 1 --branch "$BUILDROOT_VERSION" \
    https://gitlab.com/buildroot.org/buildroot.git "$SRC_DIR"
else
  git -C "$SRC_DIR" fetch --depth 1 origin "refs/tags/$BUILDROOT_VERSION:refs/tags/$BUILDROOT_VERSION"
  git -C "$SRC_DIR" checkout --detach "$BUILDROOT_VERSION"
fi

echo "Buildroot version: $(git -C "$SRC_DIR" describe --tags --exact-match)"
echo "NEXUS external tree: $ROOT_DIR/external"
echo "Output directory: $OUT_DIR"
echo "Parallel jobs: $JOBS"

make -C "$SRC_DIR" O="$OUT_DIR" \
  BR2_EXTERNAL="$ROOT_DIR/external" \
  BR2_DL_DIR="$DL_DIR" \
  nexus_rg40xx_h_defconfig

# Extract Linux before the full build so the panel tables can be embedded as
# CONFIG_EXTRA_FIRMWARE. They must be present before the kernel is configured.
make -C "$SRC_DIR" O="$OUT_DIR" \
  BR2_EXTERNAL="$ROOT_DIR/external" \
  BR2_DL_DIR="$DL_DIR" \
  linux-extract

python3 "$ROOT_DIR/scripts/install-kernel-panel-firmware.py" \
  "$OUT_DIR/build/linux-7.3.5"

# Force kernel configuration after the firmware files are staged. This also
# applies the pinned kernel patch series before the main parallel build.
make -C "$SRC_DIR" O="$OUT_DIR" \
  BR2_EXTERNAL="$ROOT_DIR/external" \
  BR2_DL_DIR="$DL_DIR" \
  linux-reconfigure

make -C "$SRC_DIR" O="$OUT_DIR" \
  BR2_EXTERNAL="$ROOT_DIR/external" \
  BR2_DL_DIR="$DL_DIR" \
  -j"$JOBS"

bash "$ROOT_DIR/scripts/make-sd-images.sh" "$OUT_DIR"

echo
echo "NEXUS kernel, root filesystem and experimental SD image build finished."
echo "Artifacts are in: $OUT_DIR/images"
echo "SD image candidates: nexus-os-rg40xx-h-lpddr3.img and nexus-os-rg40xx-h-lpddr4.img"
echo "WARNING: candidates are not tested on physical hardware. Select the matching DRAM and panel variant before use."
