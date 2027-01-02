#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT HUP INT TERM
export NEXUS_RETROARCH_SYSTEM_CONFIG="$TMP/system.cfg"
TOOL="$ROOT/external/package/nexus-retroarch-mode/src/nexus-retroarch-mode"

printf 'keep=this\nra.mode=2\nra.cfg=1\nra.mode=1\n' > "$NEXUS_RETROARCH_SYSTEM_CONFIG"

"$TOOL" status | grep -q 'Ekspert (Expert)'
"$TOOL" player
grep -qx 'keep=this' "$NEXUS_RETROARCH_SYSTEM_CONFIG"
[ "$(grep -c '^ra.mode=' "$NEXUS_RETROARCH_SYSTEM_CONFIG")" -eq 1 ]
grep -qx 'ra.mode=0' "$NEXUS_RETROARCH_SYSTEM_CONFIG"
grep -qx 'ra.cfg=1' "$NEXUS_RETROARCH_SYSTEM_CONFIG"

"$TOOL" expert
grep -qx 'ra.mode=1' "$NEXUS_RETROARCH_SYSTEM_CONFIG"
"$TOOL" config-modified
grep -qx 'ra.cfg=0' "$NEXUS_RETROARCH_SYSTEM_CONFIG"
"$TOOL" config-original
grep -qx 'ra.cfg=1' "$NEXUS_RETROARCH_SYSTEM_CONFIG"
"$TOOL" open
grep -qx 'ra.mode=2' "$NEXUS_RETROARCH_SYSTEM_CONFIG"

if "$TOOL" invalid >/dev/null 2>&1; then
    echo "invalid command unexpectedly succeeded" >&2
    exit 1
fi

echo "RetroArch mode manager tests passed."
