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
FDTOVERLAY="$OUT_DIR/host/bin/fdtoverlay"
export PATH="$OUT_DIR/host/bin:$OUT_DIR/host/sbin:$PATH"
BOARD_DIR="$ROOT_DIR/external/board/anbernic/rg40xx-h"
CONFIG="$BOARD_DIR/genimage.cfg"
UBOOT="$BINARIES_DIR/anbernic_rg35xx_h700/u-boot-sunxi-with-spl.bin"
OVERLAY="$BINARIES_DIR/sun50i-h700-anbernic-rg35xx-2024-ddr3.dtbo"

[[ -x "$GENIMAGE" ]] || { echo "Missing host genimage: $GENIMAGE" >&2; exit 1; }
[[ -x "$FDTOVERLAY" ]] || { echo "Missing host fdtoverlay: $FDTOVERLAY" >&2; exit 1; }
[[ -s "$BINARIES_DIR/Image" ]] || { echo "Missing kernel Image" >&2; exit 1; }
[[ -s "$BINARIES_DIR/rootfs.ext4" ]] || { echo "Missing rootfs.ext4" >&2; exit 1; }
[[ -s "$UBOOT" ]] || { echo "Missing universal U-Boot SPL: $UBOOT" >&2; exit 1; }
[[ -s "$OVERLAY" ]] || { echo "Missing LPDDR3 DT overlay: $OVERLAY" >&2; exit 1; }

mkdir -p "$OUT_DIR/build"
work="$(mktemp -d "$OUT_DIR/build/nexus-image-universal.XXXXXX")"
input="$work/input"
output="$work/output"
tmp="$work/tmp"
rootpath="$work/root"
cfg="$work/genimage.cfg"
mkdir -p "$input/extlinux" "$output" "$tmp" "$rootpath"

cp "$BINARIES_DIR/Image" "$input/Image"
cp "$BINARIES_DIR/rootfs.ext4" "$input/rootfs.ext4"
cp "$UBOOT" "$input/u-boot-sunxi-with-spl.bin"

# PE6 selects the original (high) or V2 (low) panel. SPL strap detection
# selects LPDDR3/LPDDR4 before the kernel starts. Prepare all four DTBs.
for panel in original v2; do
  if [[ "$panel" == "original" ]]; then
    source_dtb="$BINARIES_DIR/sun50i-h700-anbernic-rg40xx-h.dtb"
    level="high"
  else
    source_dtb="$BINARIES_DIR/sun50i-h700-anbernic-rg40xx-h-v2-panel.dtb"
    level="low"
  fi
  [[ -s "$source_dtb" ]] || { echo "Missing panel DTB: $source_dtb" >&2; exit 1; }
  cp "$source_dtb" "$input/sun50i-h700-anbernic-rg40xx-h-pe6-$level-lpddr4.dtb"
  "$FDTOVERLAY" -i "$source_dtb" -o "$input/sun50i-h700-anbernic-rg40xx-h-pe6-$level-lpddr3.dtb" "$OVERLAY"
done

cp "$input"/sun50i-h700-anbernic-rg40xx-h-pe6-*.dtb "$BINARIES_DIR/"
cat > "$input/extlinux/extlinux.conf" <<'EOF'
DEFAULT nexus
TIMEOUT 1
MENU TITLE NEXUS OS

LABEL nexus
  MENU LABEL NEXUS OS (automatic panel and DRAM detection)
  LINUX /Image
  FDT /sun50i-h700-anbernic-rg40xx-h-pe6-${panel_pe6_or_high}-${memory_type}.dtb
  APPEND root=/dev/mmcblk0p${pp_slot} rootwait rw console=ttyS0,115200 loglevel=4 ${pp_bc} nexus_panel=${panel_boot} nexus_dram=${memory_type}
EOF
cp "$input/extlinux/extlinux.conf" "$BINARIES_DIR/nexus-extlinux.conf"

while IFS= read -r line; do
  if [[ "$line" == *"@files"* ]]; then
    for f in Image u-boot-sunxi-with-spl.bin       sun50i-h700-anbernic-rg40xx-h-pe6-high-lpddr3.dtb       sun50i-h700-anbernic-rg40xx-h-pe6-high-lpddr4.dtb       sun50i-h700-anbernic-rg40xx-h-pe6-low-lpddr3.dtb       sun50i-h700-anbernic-rg40xx-h-pe6-low-lpddr4.dtb; do
      printf '\t\tfile %s { image = "%s" }\n' "$f" "$f" >> "$cfg"
    done
    printf '\t\tfile extlinux/extlinux.conf { image = "extlinux/extlinux.conf" }\n' >> "$cfg"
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
cp "$image" "$BINARIES_DIR/nexus-os-rg40xx-h-universal-ab.img"
(
  cd "$BINARIES_DIR"
  sha256sum nexus-os-rg40xx-h-universal-ab.img > NEXUS-SD-IMAGES-SHA256SUMS
)

echo
echo "Created experimental universal A/B image: $BINARIES_DIR/nexus-os-rg40xx-h-universal-ab.img"
echo "p1=BOOT, p2=SYSTEM-A, p3=USERDATA, p4=SYSTEM-B."
echo "SPL auto-detects LPDDR3/LPDDR4; U-Boot reads PE6 to select the panel."
echo "Do NOT flash until U-Boot, A/B fallback and suspend are tested on hardware."
