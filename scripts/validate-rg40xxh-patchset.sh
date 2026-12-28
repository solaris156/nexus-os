#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
PATCH_DIR="$ROOT_DIR/external/board/anbernic/rg40xx-h/rg40xxh-os-reference/patches/linux"
HASH_FILE="$ROOT_DIR/external/board/anbernic/rg40xx-h/rg40xxh-os-reference/linux.hash"
KERNEL_VERSION="7.3.10"
KERNEL_ARCHIVE="linux-${KERNEL_VERSION}.tar.xz"
KERNEL_URL="https://cdn.kernel.org/pub/linux/kernel/v7.x/${KERNEL_ARCHIVE}"

for cmd in awk curl patch sha256sum tar; do
    command -v "$cmd" >/dev/null 2>&1 || {
        printf 'ERROR: missing required command: %s\n' "$cmd" >&2
        exit 127
    }
done

[[ -d "$PATCH_DIR" ]] || { echo "ERROR: Linux patch directory not found" >&2; exit 2; }
[[ -s "$HASH_FILE" ]] || { echo "ERROR: Linux hash file not found" >&2; exit 2; }

EXPECTED_SHA="$(awk -v file="$KERNEL_ARCHIVE" '$3 == file { print $2; exit }' "$HASH_FILE")"
[[ "$EXPECTED_SHA" =~ ^[[:xdigit:]]{64}$ ]] || {
    echo "ERROR: no valid SHA-256 entry for $KERNEL_ARCHIVE" >&2
    exit 2
}

WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/nexus-h700-patchcheck.XXXXXX")"
cleanup() { rm -rf -- "$WORK_DIR"; }
trap cleanup EXIT

mkdir -p "$WORK_DIR/linux"
echo "[1/4] Downloading Linux $KERNEL_VERSION"
curl --fail --location --retry 3 --silent --show-error "$KERNEL_URL" -o "$WORK_DIR/$KERNEL_ARCHIVE"

echo "[2/4] Verifying upstream archive checksum"
printf '%s  %s\n' "$EXPECTED_SHA" "$WORK_DIR/$KERNEL_ARCHIVE" | sha256sum --check --status || {
    echo "ERROR: Linux archive SHA-256 mismatch" >&2
    exit 1
}

echo "[3/4] Extracting clean kernel source"
tar -xJf "$WORK_DIR/$KERNEL_ARCHIVE" --strip-components=1 -C "$WORK_DIR/linux"

echo "[4/4] Applying imported Linux patches (strict, zero fuzz)"
shopt -s nullglob
patches=("$PATCH_DIR"/*.patch)
(( ${#patches[@]} > 0 )) || { echo "ERROR: no Linux patches found" >&2; exit 2; }
for patch_file in "${patches[@]}"; do
    echo "APPLY: $(basename "$patch_file")"
    patch --batch --forward -p1 -F0 -i "$patch_file" -d "$WORK_DIR/linux"
done

echo "RESULT: PASS — ${#patches[@]} Linux patches applied cleanly to Linux $KERNEL_VERSION"
