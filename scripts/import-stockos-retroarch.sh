#!/bin/sh
# Extract the untouched Stock OS Mod RetroArch executable from a mounted rootfs.
set -eu

if [ "$#" -ne 2 ]; then
    echo "Użycie: $0 <katalog-zamontowanego-rootfs> <katalog-wynikowy>" >&2
    exit 2
fi

ROOT=$1
DEST=$2
SOURCE="$ROOT/mnt/vendor/deep/retro/retroarch"

if [ ! -x "$SOURCE" ]; then
    echo "Nie znaleziono wykonywalnego pliku: $SOURCE" >&2
    echo "Podaj katalog główny zamontowanej partycji systemowej Stock OS Mod." >&2
    exit 1
fi
if ! command -v readelf >/dev/null 2>&1; then
    echo "Brak readelf. Zainstaluj binutils przed importem." >&2
    exit 1
fi

mkdir -p "$DEST"
install -m 0755 "$SOURCE" "$DEST/retroarch"
if ! readelf -h "$DEST/retroarch" | grep -q 'AArch64'; then
    rm -f "$DEST/retroarch"
    echo "Plik nie jest binarnym ELF dla AArch64. Przerwano import." >&2
    exit 1
fi

{
    echo "source=cbepx-me/Anbernic-H700-RG-xx-StockOS-Modification"
    echo "source_path=/mnt/vendor/deep/retro/retroarch"
    echo "architecture=AArch64"
    echo "sha256=$(sha256sum "$DEST/retroarch" | awk '{print $1}')"
    echo
    echo "[ELF_NEEDED]"
    readelf -d "$DEST/retroarch" | sed -n 's/.*Shared library: \[\(.*\)\].*/\1/p'
} > "$DEST/retroarch.stockos.manifest"

echo "Zaimportowano oryginalny plik RetroArch bez zmian:"
echo "  $DEST/retroarch"
echo "  $DEST/retroarch.stockos.manifest"
echo "Lista DT_NEEDED jest tylko wstępną listą zależności; sprawdź ją względem bibliotek NEXUS."
