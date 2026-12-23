# Architecture

## Principles
NEXUS OS is intended to be a small, modular Buildroot-based Linux system.
The project will separate the immutable base system from optional applications
and user data wherever the selected boot/update design permits.

## Layers
1. Boot chain: bootloader, kernel, DTB and init.
2. Base system: Buildroot userspace, BusyBox, libraries and device services.
3. Hardware abstraction: display, input, audio, storage, wireless, battery and power.
4. Frontend: launcher and settings.
5. Gaming: RetroArch, standalone emulators and PortMaster, subject to compatibility.
6. Optional services: SSH, SMB and synchronization, disabled by default.
7. Maintenance: updater, backup, diagnostics and recovery.

## Compatibility rule
Do not combine a BSP kernel/userspace/DTB set with a mainline stack without
documented compatibility evidence. Mainline/Panfrost and vendor/BSP-derived
stacks may require different boot chains and drivers.

## Configuration
Device-specific options belong under configs/ and board/anbernic/rg40xx-h/.
Custom Buildroot packages belong in the external tree.

## Updates
The update design must include integrity verification, rollback or recovery,
power-loss handling and separation between system and user data.
