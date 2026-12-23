# Boot chain and experimental SD layout

The boot chain is device-specific. NEXUS uses the mainline H700 U-Boot/TF-A
integration as a starting point, but the result is not yet validated on the
physical RG40XX H.

## Candidate boot sequence
1. H700 Boot ROM reads the raw SPL from the microSD.
2. SPL initializes DRAM using the LPDDR3 or LPDDR4-specific configuration.
3. U-Boot loads boot.scr from the FAT32 boot partition.
4. boot.scr reads nexus-boot.conf and selects the panel DTB.
5. U-Boot loads the Linux Image and DTB.
6. Linux mounts /dev/mmcblk0p2 as its ext4 root filesystem.
7. S02nexus-data mounts /dev/mmcblk0p3 at /userdata.

## Candidate partition layout
- Raw SPL: offset 8 KiB, outside the partition table.
- Partition 1: FAT32, label NEXUSBOOT, contains Image, boot.scr, DTBs,
  optional DDR3 overlay and nexus-boot.conf.
- Partition 2: ext4, label NEXUSROOT, contains the Buildroot root filesystem.
- Partition 3: ext4, label NEXUSDATA, contains ROMs, BIOS files, saves,
  save states and user configuration.

The root argument is currently /dev/mmcblk0p2. This assumes the boot microSD
is enumerated as mmcblk0, which must be checked in the first serial boot log.
If the board enumerates it differently, the boot script must be corrected
before the image is considered usable.

## Candidate image names
- nexus-os-rg40xx-h-lpddr3.img
- nexus-os-rg40xx-h-lpddr4.img

These are separate bootloader/DRAM candidates. They are not interchangeable.

## Panel selection
The boot configuration supports:
- h700_model=rg40xx-h
- h700_model=rg40xx-h-v2-panel

The default is the standard panel. Change this only after identifying the
panel fitted to the actual console.

## Safety and release gate
Do not write either image to the original stock card or internal storage.
Before a physical test, identify DRAM and panel revision, preserve a recovery
card and use a separate microSD. The candidate images must pass boot, display,
controls, power and recovery tests before being called bootable or stable.
