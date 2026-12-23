#!/bin/sh
set -eu

echo "NEXUS OS host check"
for cmd in git make python3; do
  if command -v "$cmd" >/dev/null 2>&1; then
    printf "OK   %s: " "$cmd"
    command -v "$cmd"
  else
    printf "MISS %s\n" "$cmd"
  fi
done

if command -v gcc >/dev/null 2>&1; then
  echo "OK   gcc"
else
  echo "INFO gcc not found (may be installed inside the Linux build VM)"
fi

echo
echo "Basic tool check only; this does not validate a Buildroot toolchain."
