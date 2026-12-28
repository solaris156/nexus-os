#!/usr/bin/env bash
set -euo pipefail

if [[ ! -r /etc/os-release ]]; then
  echo "Nie można rozpoznać dystrybucji Linux." >&2
  exit 1
fi
. /etc/os-release
case "${ID:-}" in
  debian|ubuntu) ;;
  *)
    echo "Obsługiwane systemy: Debian 13 i Ubuntu. Wykryto: ${PRETTY_NAME:-unknown}" >&2
    exit 1
    ;;
esac

if ! command -v apt-get >/dev/null 2>&1; then
  echo "Brak apt-get; ten skrypt obsługuje dystrybucje Debian/Ubuntu." >&2
  exit 1
fi

echo "Przygotowanie środowiska NEXUS OS dla ${PRETTY_NAME:-Debian/Ubuntu}"
sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  bc bison build-essential bzip2 ca-certificates cmake cpio device-tree-compiler \
  file flex g++ gcc gawk git gzip libelf-dev libffi-dev libgmp-dev liblz4-dev \
  libmpc-dev libmpfr-dev libncurses-dev libssl-dev libzstd-dev make openssl \
  patch perl pkg-config python3 python3-dev python3-pip python3-venv rsync \
  tar unzip wget xz-utils zstd

mkdir -p "$HOME/nexus-work"/{src,dl,output,backup}
chmod 700 "$HOME/nexus-work"

cat <<'EOF'
Środowisko narzędziowe NEXUS OS jest przygotowane.

Workspace:
  ~/nexus-work/src
  ~/nexus-work/dl
  ~/nexus-work/output
  ~/nexus-work/backup

Skrypt nie usuwa żadnych projektów ani danych.
Nie wybiera konfiguracji kernela, bootloadera ani wariantu pamięci DRAM.
Przed kompilacją uruchom: make host-check
EOF
