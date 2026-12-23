#!/bin/sh
set -eu

echo "NEXUS OS Ubuntu host check"
missing=0
for cmd in git make python3 gcc g++ gawk bc bison flex cpio file patch perl rsync wget unzip pkg-config openssl; do
  if command -v "$cmd" >/dev/null 2>&1; then
    printf "OK   %-12s %s\n" "$cmd" "$(command -v "$cmd")"
  else
    printf "MISS %s\n" "$cmd"
    missing=1
  fi
done

echo
if [ "$missing" -ne 0 ]; then
  echo "Some host tools are missing. Run scripts/provision-ubuntu.sh."
  exit 1
fi

echo "Host tools look ready. This does not validate the Buildroot configuration or device hardware."
