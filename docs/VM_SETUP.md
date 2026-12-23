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
   use compatible emulation mode and expect slower builds.
4. Select an Ubuntu 24.04 LTS x86_64 ISO.
5. Start with 2 CPU cores and 3 GB RAM. Increase only if macOS remains stable.
6. Create a dynamically allocated virtual disk sized to actual free space.
7. Install Ubuntu in Polish, with Polish keyboard and Europe/Warsaw timezone.
8. Keep Buildroot source, downloads and output on the VM's native ext4 filesystem.

## After Ubuntu installation
Clone the repository:

    git clone https://github.com/solaris156/nexus-os.git
    cd nexus-os
    bash scripts/provision-ubuntu.sh

Then validate and build:

    make validate
    make host-check
    make build-rootfs

The build script fetches Buildroot 2026.11 and generates kernel, rootfs,
U-Boot variants and two experimental SD image candidates. It defaults to
~/nexus-work and two parallel jobs.

## Build constraints
The host has 8 GB RAM. Start with 2 vCPUs and 3 GB VM RAM. Do not build in a
macOS shared folder or on an exFAT-mounted external disk. Use the external SSD
for backups and exported images only.

## Safety
The VM setup does not require connecting the Anbernic or writing to internal
storage. Physical tests will use a separate microSD only. The LPDDR3 and LPDDR4
images are not interchangeable; identify the console's DRAM type first.
