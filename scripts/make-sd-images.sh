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

  for panel in original v2; do
    if [[ "$panel" == "original" ]]; then
      model="rg40xx-h"
      dtb="sun50i-h700-anbernic-rg40xx-h.dtb"
    else
      model="rg40xx-h-v2-panel"
      dtb="sun50i-h700-anbernic-rg40xx-h-v2-panel.dtb"
    fi
    [[ -s "$BINARIES_DIR/$dtb" ]] || { echo "Missing panel DTB: $dtb" >&2; exit 1; }

    mkdir -p "$OUT_DIR/build"
    work="$(mktemp -d "$OUT_DIR/build/nexus-image-$dram-$panel.XXXXXX")"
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
    cp "$BINARIES_DIR/$dtb" "$input/$dtb"

    if [[ "$dram" == "lpddr3" ]]; then
      overlay="sun50i-h700-anbernic-rg35xx-2024-ddr3.dtbo"
      [[ -s "$BINARIES_DIR/$overlay" ]] || { echo "Missing DDR3 overlay: $overlay" >&2; exit 1; }
      cp "$BINARIES_DIR/$overlay" "$input/$overlay"
    fi

    cat > "$input/nexus-boot.conf" <<EOF
h700_model=$model
h700_dram=$dram
EOF

    # Generate a per-variant FAT file list; do not ship the other panel DTB.
    while IFS= read -r line; do
      if [[ "$line" == *"@files"* ]]; then
        for file in Image boot.scr nexus-boot.conf "$dtb"; do
          printf '\t\tfile %s { image = "%s" }\n' "$file" "$file" >> "$cfg"
        done
        if [[ "$dram" == "lpddr3" ]]; then
          printf '\t\tfile %s { image = "%s" }\n' "$overlay" "$overlay" >> "$cfg"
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
    cp "$image" "$BINARIES_DIR/nexus-os-rg40xx-h-$dram-$panel-panel.img"
    echo "Created candidate image: $BINARIES_DIR/nexus-os-rg40xx-h-$dram-$panel-panel.img"
  done
done

(
  cd "$BINARIES_DIR"
  sha256sum \
    nexus-os-rg40xx-h-lpddr3-original-panel.img \
    nexus-os-rg40xx-h-lpddr3-v2-panel.img \
    nexus-os-rg40xx-h-lpddr4-original-panel.img \
    nexus-os-rg40xx-h-lpddr4-v2-panel.img > NEXUS-SD-IMAGES-SHA256SUMS
)

echo
echo "Created four experimental SD image candidates (2 DRAM x 2 panel variants)."
echo "Do NOT flash until the exact DRAM and panel revision are identified."
echo "Bootloader DRAM timings remain subject to hardware validation."
