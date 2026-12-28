#!/bin/sh
set -eu

echo "NEXUS OS host check (Debian 13 / Ubuntu)"
missing=0

if [ -r /etc/os-release ]; then
  . /etc/os-release
  case "${ID:-}" in
    debian|ubuntu) printf "OS   %-12s %s\n" "${ID}" "${VERSION_ID:-unknown}" ;;
    *) printf "WARN Niezweryfikowana dystrybucja: %s\n" "${PRETTY_NAME:-unknown}" ;;
  esac
else
  echo "WARN Brak /etc/os-release; nie można rozpoznać dystrybucji."
fi

for cmd in git make python3 gcc g++ gawk bc bison flex cpio file patch perl rsync wget unzip pkg-config openssl cmake dtc zstd xz tar gzip; do
  if command -v "$cmd" >/dev/null 2>&1; then
    printf "OK   %-12s %s\n" "$cmd" "$(command -v "$cmd")"
  else
    printf "MISS %s\n" "$cmd"
    missing=1
  fi
done

echo
if [ "$missing" -ne 0 ]; then
  echo "Brakuje narzędzi hosta. Na Debianie 13 uruchom: bash scripts/provision-debian.sh"
  exit 1
fi

echo "Narzędzia hosta są dostępne. To nie potwierdza poprawności konfiguracji Buildroot ani działania sprzętu."
