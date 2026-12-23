# Development host

Planned environment:
- macOS host on Intel hardware.
- Ubuntu 24.04 LTS x86_64 virtual machine, after confirming host virtualization support.
- Build and output directories on the VM's native ext4 virtual disk.
- External SSD for backups and exported images, not as the active Buildroot
  build tree if formatted exFAT.

The host has 8 GB RAM. Start conservatively:
- 2 vCPUs.
- 3 GB RAM for the VM, adjust only if macOS remains stable.
- Dynamically allocated virtual disk sized to actual free host storage.
- Build parallelism initially limited to 2 jobs.

Before creating the VM, check free internal disk space and confirm the
virtualization application supports the host architecture. Do not store the
Buildroot build tree on a macOS shared folder or exFAT volume.

See [VM_SETUP.md](VM_SETUP.md) for the installation steps.

## Build
From the repository root in Ubuntu:

    make validate
    make host-check
    make build-rootfs

The build script pins Buildroot 2026.11 and places its source, download cache
and output under ~/nexus-work by default. Override with NEXUS_WORKDIR.
Use JOBS=2 initially.

The current target builds a development root filesystem only. It does not
include the final kernel, DTB, H700 bootloader or flashable SD-card layout.
make build-rootfs must not be interpreted as producing a bootable image.

## Suggested host checks on macOS
    df -h /
    sysctl -n hw.memsize
    system_profiler SPHardwareDataType
