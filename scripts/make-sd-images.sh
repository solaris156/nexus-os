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
export PATH="$OUT_DIR/host/bin:$OUT_DIR/host/sbin:$PATH"
BOARD_DIR="$ROOT_DIR/external/board/anbernic/rg40xx-h"
CONFIG="$BOARD_DIR/genimage.cfg"

PANEL_VARIANT="${NEXUS_PANEL:-original}"
case "$PANEL_VARIANT" in
  original) H700_MODEL="rg40xx-h" ;;
  v2) H700_MODEL="rg40xx-h-v2-panel" ;;
  *) echo "Invalid NEXUS_PANEL=$PANEL_VARIANT (use original or v2)." >&2; exit 2 ;;
esac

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

  # Use a unique work directory. Never delete an existing build or diagnostic
  # directory: interrupted builds must remain available for inspection.
  mkdir -p "$OUT_DIR/build"
  work="$(mktemp -d "$OUT_DIR/build/nexus-image-$dram.XXXXXX")"
  input="$work/input"
  output="$work/output"
  tmp="$work/tmp"
  rootpath="$work/root"
  cfg="$work/genimage.cfg"
  mkdir -p "$input" "$output" "$tmp" "$rootpath"

  cp "$BINARIES_DIR/Image" "$input/Image"
  cp "$BINARIES_DIR/boot.scr" "$input/boot.scr"
  cp "$BINARIES_DIR/rootfs.ext4" "$input/rootfs.ext4"
  cp "$uboot" "$input/u-boot-sunxi-with-spl.bin"
  cp "$BINARIES_DIR/sun50i-h700-anbernic-rg40xx-h.dtb" "$input/"
  cp "$BINARIES_DIR/sun50i-h700-anbernic-rg40xx-h-v2-panel.dtb" "$input/"

  if [[ "$dram" == "lpddr3" ]]; then
    cp "$BINARIES_DIR/sun50i-h700-anbernic-rg35xx-2024-ddr3.dtbo" "$input/"
  fi

  cat > "$input/nexus-boot.conf" <<EOF
h700_model=$H700_MODEL
h700_dram=$dram
EOF

  # genimage expects explicit file declarations inside the vfat section.
  # The DDR3 overlay is included only in the LPDDR3 image.
  while IFS= read -r line; do
    if [[ "$line" == *"@files"* ]]; then
      for f in Image boot.scr nexus-boot.conf \
        sun50i-h700-anbernic-rg40xx-h.dtb \
        sun50i-h700-anbernic-rg40xx-h-v2-panel.dtb; do
        printf '\t\tfile %s { image = "%s" }\n' "$f" "$f" >> "$cfg"
      done
      if [[ "$dram" == "lpddr3" ]]; then
        printf '\t\tfile sun50i-h700-anbernic-rg35xx-2024-ddr3.dtbo { image = "sun50i-h700-anbernic-rg35xx-2024-ddr3.dtbo" }\n' >> "$cfg"
      fi
    else
      printf '%s\n' "$line" >> "$cfg"
    fi
  done < "$CONFIG"

  "$GENIMAGE" \
    --config "$cfg" \
    --rootpath "$rootpath" \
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
