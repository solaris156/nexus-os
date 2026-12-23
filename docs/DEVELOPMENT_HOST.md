# Development host

Planned environment:
- macOS host on Intel hardware.
- Ubuntu 24.04 LTS x86_64 virtual machine (subject to host compatibility).
- Build and output directories on the VM's native ext4 virtual disk.
- External SSD for backups and exported images, not as the active Buildroot
  build tree if formatted exFAT.

The host has 8 GB RAM. Start conservatively:
- 2 vCPUs.
- 3 GB RAM for the VM, adjust only if host stability permits.
- 100–120 GB virtual disk, subject to available host storage.
- Build parallelism initially limited to make -j2.

Before creating the VM, check free internal disk space and confirm the
virtualization application supports the host architecture. Do not store the
Buildroot build tree on a macOS shared folder or exFAT volume.

Suggested initial checks on macOS:
    df -h /
    sysctl -n hw.memsize
    system_profiler SPHardwareDataType
