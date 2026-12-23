#!/usr/bin/env bash
set -euo pipefail

if [[ ! -r /etc/os-release ]] || ! grep -qi 'ubuntu' /etc/os-release; then
  echo "This script is intended for Ubuntu." >&2
  exit 1
fi

echo "Updating Ubuntu package indexes..."
sudo apt-get update

echo "Installing NEXUS OS build dependencies..."
sudo apt-get install -y --no-install-recommends \
  bc bison build-essential ca-certificates cpio file flex g++ gcc git \
  lib ncurses-dev libssl-dev make patch perl python3 python3-pip \
  rsync unzip wget xz-utils

mkdir -p "$HOME/nexus-work"/{src,dl,output,backup}
chmod 700 "$HOME/nexus-work"

cat <<'EOF'
Ubuntu build environment is prepared.

Workspace:
  ~/nexus-work/src
  ~/nexus-work/dl
  ~/nexus-work/output
  ~/nexus-work/backup

This script only installs general build tools. It does not select a kernel,
bootloader, DTB, Buildroot release or create a bootable RG40XX H image.
Keep build directories on the VM's native ext4 filesystem.
EOF
