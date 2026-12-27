#!/bin/sh
set -eu

echo "NEXUS OS host check (Debian/Ubuntu)"
if [ -r /etc/os-release ]; then
  . /etc/os-release
  printf "OS: %s %s\n" "${PRETTY_NAME:-unknown}" "${VERSION_ID:-}"
  case "${ID:-}" in
    debian|ubuntu) ;;
    *) echo "WARN: host is not Debian or Ubuntu; compatibility is not verified." ;;
  esac
else
  echo "WARN: /etc/os-release not found."
fi

arch="$(uname -m)"
printf "Architecture: %s\n" "$arch"
if [ "$arch" != "x86_64" ]; then
  echo "ERROR: Build host must be x86_64 for the current toolchain workflow." >&2
  exit 1
fi

missing=0
for cmd in git make gcc g++ python3 perl bash tar gzip bzip2 xz cpio file patch rsync wget curl unzip gawk bc bison flex pkg-config openssl sha256sum; do
  if command -v "$cmd" >/dev/null 2>&1; then
    printf "OK   %-12s %s\n" "$cmd" "$(command -v "$cmd")"
  else
    printf "MISS %s\n" "$cmd"
    missing=1
  fi
done

echo
if command -v nproc >/dev/null 2>&1; then
  printf "CPU threads: %s\n" "$(nproc)"
fi
if command -v free >/dev/null 2>&1; then
  free -h
fi
workdir="${NEXUS_WORKDIR:-$HOME/nexus-work}"
[ -d "$workdir" ] || workdir="$HOME"
df -h "$workdir"

if [ "$missing" -ne 0 ]; then
  cat >&2 <<'EOF'
Missing host tools. On Debian 13, install the common prerequisites with:
sudo apt update
sudo apt install build-essential bc bison cpio file flex gawk git make patch perl python3 pkg-config rsync unzip wget curl xz-utils openssl
EOF
  exit 1
fi

echo
echo "Host prerequisites look ready."
echo "This check does not validate Buildroot Kconfig, patch applicability, or hardware."
echo "For this 8 GB development host, begin with JOBS=2."
