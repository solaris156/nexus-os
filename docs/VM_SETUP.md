# Ubuntu build VM on macOS (Intel)

This guide prepares a reproducible Linux build environment for NEXUS OS.
The VM is created by the user in UTM; this repository cannot create or
partition a VM on the local Mac.

## Before creating the VM
On macOS, run:

    df -h /
    sysctl -n hw.memsize
    system_profiler SPHardwareDataType

Check available free space. Do not allocate a 100–120 GB virtual disk unless
the host has enough free capacity. Keep several tens of GB free on macOS.

## UTM
1. Download UTM from https://mac.getutm.app/.
2. Confirm the downloaded build supports the Intel Mac host.
3. Create a new virtual machine and choose Virtualize if supported, otherwise
   use the compatible emulation mode and expect slower builds.
4. Select an Ubuntu 24.04 LTS x86_64 ISO.
5. Start with 2 CPU cores and 3 GB RAM. Increase only if macOS remains stable.
6. Create a dynamically allocated virtual disk; choose a size based on the
   actual free space. Aim for 100 GB or more if available, but do not force it.
7. Install Ubuntu in Polish, with Polish keyboard and Europe/Warsaw timezone.
8. Keep the Buildroot source, downloads and output directories inside the
   VM's native ext4 filesystem.

## After Ubuntu installation
Copy this repository into the VM or clone it:

    git clone https://github.com/solaris156/nexus-os.git
    cd nexus-os
    chmod +x scripts/provision-ubuntu.sh
    ./scripts/provision-ubuntu.sh

The script installs common build dependencies and creates ~/nexus-work.
It does not download or compile Buildroot and does not configure device boot.

## Build constraints
The host has 8 GB RAM. Start with:

    make -j2

Do not build in a macOS shared folder or on an exFAT-mounted external disk.
Use the external SSD for backups and exported images only.

## Safety
The VM setup does not require connecting the Anbernic or writing to its
internal storage. Hardware testing will use a separate microSD only.
