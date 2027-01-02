#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: bash scripts/make-sd-images.sh <buildroot-output-dir>" >&2
  exit 2
fi

OUT_DIR="$(cd "$1" && pwd)"
BINARIES_DIR="$OUT_DIR/images"
GENIMAGE="$OUT_DIR/host/bin/genimage"
BOARD_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../external/board/anbernic/rg40xx-h" && pwd)"
CONFIG="$BOARD_DIR/genimage.cfg"
UBOOT="$BINARIES_DIR/anbernic_rg35xx_h700/u-boot-sunxi-with-spl.bin"
ROOTFS="$BINARIES_DIR/rootfs.ext4"

[[ -x "$GENIMAGE" ]] || { echo "Missing host genimage: $GENIMAGE" >&2; exit 1; }
[[ -s "$ROOTFS" ]] || { echo "Missing rootfs.ext4" >&2; exit 1; }
[[ -s "$UBOOT" ]] || { echo "Missing universal U-Boot SPL: $UBOOT" >&2; exit 1; }
[[ -s "$BINARIES_DIR/nexus-extlinux.conf" ]] || { echo "Missing slot-local extlinux.conf" >&2; exit 1; }

for dtb in \
  sun50i-h700-anbernic-rg40xx-h-pe6-high-lpddr3.dtb \
  sun50i-h700-anbernic-rg40xx-h-pe6-high-lpddr4.dtb \
  sun50i-h700-anbernic-rg40xx-h-pe6-low-lpddr3.dtb \
  sun50i-h700-anbernic-rg40xx-h-pe6-low-lpddr4.dtb; do
  [[ -s "$BINARIES_DIR/$dtb" ]] || { echo "Missing auto-detected DTB: $dtb" >&2; exit 1; }
done

mkdir -p "$OUT_DIR/build"
work="$(mktemp -d "$OUT_DIR/build/nexus-image-universal.XXXXXX")"
input="$work/input"
output="$work/output"
tmp="$work/tmp"
rootpath="$work/root"
mkdir -p "$input/extlinux" "$output" "$tmp" "$rootpath"

cp "$UBOOT" "$input/u-boot-sunxi-with-spl.bin"
cp "$ROOTFS" "$input/rootfs.ext4"
cat > "$input/extlinux/README.txt" <<'EOF'
NEXUS OS boot partition.
U-Boot stores the optional panel-swap marker at extlinux/panel-swap.
Kernel, Device Trees and extlinux.conf are stored in each A/B system partition.
EOF

"$GENIMAGE" \
  --config "$CONFIG" \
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
echo "p1=BOOT/panel-swap, p2=SYSTEM-A (kernel+DTB+rootfs), p3=USERDATA, p4=SYSTEM-B."
echo "Each system slot contains its own kernel, extlinux.conf and four PE6/DRAM DTB choices."
echo "Do NOT flash until U-Boot, A/B fallback and suspend are tested on hardware."
