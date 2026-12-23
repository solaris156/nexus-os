#!/bin/sh
set -eu

required="
README.md
Makefile
external/external.desc
external/Config.in
external/external.mk
configs/nexus_rg40xx_h_defconfig
docs/ARCHITECTURE.md
docs/HARDWARE_AUDIT.md
docs/BOOT_CHAIN.md
docs/ROADMAP.md
docs/TEST_PLAN.md
"

missing=0
for path in $required; do
  if [ -f "$path" ]; then
    printf "OK   %s\n" "$path"
  else
    printf "MISS %s\n" "$path"
    missing=1
  fi
done

if [ "$missing" -ne 0 ]; then
  echo "Repository validation failed."
  exit 1
fi

echo "Repository structure looks complete (not a build or boot test)."
