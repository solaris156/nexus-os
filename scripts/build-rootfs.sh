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

make -C "$SRC_DIR" O="$OUT_DIR" \
  BR2_EXTERNAL="$ROOT_DIR/external" \
  BR2_DL_DIR="$DL_DIR" \
  -j"$JOBS"

echo
echo "Kernel and root filesystem build finished."
echo "Artifacts are in: $OUT_DIR/images"
echo "Expected outputs: Image, RG40XX H DTB variants, rootfs.tar and rootfs.ext4."
echo "WARNING: no H700 bootloader or flashable SD-card image is produced yet."
