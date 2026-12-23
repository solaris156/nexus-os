#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: bash scripts/make-sd-images.sh <buildroot-output-dir>" >&2
  exit 2
fi

OUT_DIR="$(cd "$1" && pwd)"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BINARIES_DIR="$OUT_DIR/images"
GENIMAGE="$OUT_DIR/host/bin/genimage"
BOARD_DIR="$ROOT_DIR/external/board/anbernic/rg40xx-h"
CONFIG="$BOARD_DIR/genimage.cfg"

[[ -x "$GENIMAGE" ]] || { echo "Missing host genimage: $GENIMAGE" >&2; exit 1; }
[[ -s "$BINARIES_DIR/Image" ]] || { echo "Missing kernel Image" >&2; exit 1; }
[[ -s "$BINARIES_DIR/rootfs.ext4" ]] || { echo "Missing rootfs.ext4" >&2; exit 1; }
[[ -s "$BINARIES_DIR/boot.scr" ]] || { echo "Missing boot.scr" >&2; exit 1; }

for dram in lpddr4 lpddr3; do
  case "$dram" in
    lpddr4) uboot="$BINARIES_DIR/anbernic_rg35xx_h700/u-boot-sunxi-with-spl.bin" ;;
    lpddr3) uboot="$BINARIES_DIR/anbernic_rg35xx_h700_lpddr3/u-boot-sunxi-with-spl.bin" ;;
  esac
  [[ -s "$uboot" ]] || { echo "Missing $dram U-Boot SPL: $uboot" >&2; exit 1; }

  work="$OUT_DIR/build/nexus-image-$dram"
  input="$work/input"
  output="$work/output"
  tmp="$work/tmp"
  rm -rf "$work"
  mkdir -p "$input" "$output" "$tmp"

  cp "$BINARIES_DIR/Image" "$input/Image"
  cp "$BINARIES_DIR/boot.scr" "$input/boot.scr"
  cp "$BINARIES_DIR/rootfs.ext4" "$input/rootfs.ext4"
  cp "$uboot" "$input/u-boot-sunxi-with-spl.bin"
  cp "$BINARIES_DIR/sun50i-h700-anbernic-rg40xx-h.dtb" "$input/"
  cp "$BINARIES_DIR/sun50i-h700-anbernic-rg40xx-h-v2-panel.dtb" "$input/"
  cp "$BINARIES_DIR/sun50i-h700-anbernic-rg35xx-2024-ddr3.dtbo" "$input/"

  cat > "$input/nexus-boot.conf" <<EOF
h700_model=rg40xx-h
h700_dram=$dram
EOF

  "$GENIMAGE" \
    --config "$CONFIG" \
    --rootpath "$OUT_DIR/target" \
    --inputpath "$input" \
    --outputpath "$output" \
    --tmppath "$tmp"

  image="$output/nexus-os.img"
  [[ -s "$image" ]] || { echo "genimage did not create $image" >&2; exit 1; }
  cp "$image" "$BINARIES_DIR/nexus-os-rg40xx-h-$dram.img"
  echo "Created candidate image: $BINARIES_DIR/nexus-os-rg40xx-h-$dram.img"
done

(
  cd "$BINARIES_DIR"
  sha256sum nexus-os-rg40xx-h-lpddr3.img nexus-os-rg40xx-h-lpddr4.img > NEXUS-SD-IMAGES-SHA256SUMS
)

echo
echo "Experimental SD images created for both DRAM variants."
echo "Do NOT flash until the device DRAM and panel revision are identified."
echo "These images have not been tested on physical RG40XX H hardware."
