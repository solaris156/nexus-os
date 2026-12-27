# NEXUS OS — upstream integration and build plan

**Target:** Anbernic RG40XX H / Allwinner H700  
**Audit date:** 2026-12-27  
**Status:** integration branch; source audit and CI build in progress. No image is approved for flashing.

## Direction

NEXUS is a source-built distribution, not a remix of six binary firmware images. Keep one Buildroot tree, one root filesystem, one package/toolchain snapshot and one selected kernel/device-tree stack. Use Batocera, ROCKNIX, KNULLI, muOS, MinUI and StockMod as upstream sources of individual features, patches, configuration and UX ideas.

## Current upstream snapshot

The machine-readable record is [../configs/upstream-lock.json](../configs/upstream-lock.json).

| Project | Snapshot | NEXUS use |
|---|---|---|
| Batocera | 45, 2026-12-05 | Main H700 board/kernel/emulator integration reference. Its RG40XX H image target is specifically v2 panel + LPDDR3. |
| ROCKNIX | 20261202; H700 images built 20261201 | Compare H700 device support, DDR3/DDR4 variants, drivers and power management. |
| muOS | 2612 Supernova | Performance, fast boot, PortMaster and frontend behaviour reference. |
| KNULLI | 20251230 Gladiator II | EmulationStation, controls, Bluetooth, HDMI and suspend reference. |
| MinUI | 20251127-1 | Minimal launcher and save/resume UX reference; RG40XXH is Legacy and upstream is archived. |
| StockMod | 4.1.0 candidate | Stock compatibility, Game Manager and device utility reference; verify upstream release/tag before import. |

These snapshots are starting references, not proof that all code is compatible or that every item is the latest upstream commit. The lock must be refreshed from the official release/repository before each promotion.

## Base system

- Buildroot 2026.11 remains the single build framework already pinned by this repository.
- Linux 7.3.5 remains the current NEXUS candidate only. It must be compared with the H700 kernel trees in Batocera 45 and ROCKNIX 20261202.
- Do not combine kernel patches from different kernel baselines without testing each patch against a clean source tree.
- Do not copy prebuilt executables or whole root filesystems from other distributions into NEXUS. Rebuild packages from source using NEXUS' Buildroot toolchain.
- Keep stock bootloader/kernel extraction and all DRAM/panel variants clearly separated. Do not select or flash an image until the physical device revision is identified.

## Emulator plan

Keep RetroArch as the primary frontend. Audit and build the newest stable compatible versions of its cores from upstream source, pinning exact commits and hashes. Evaluate standalone PPSSPP, Flycast, MAME, DOSBox Staging, DuckStation and ScummVM. Dolphin and PCSX2 remain reference-only until performance evidence justifies them on Cortex-A53, Mali-G31 and 1 GB RAM.

A package is not marked supported just because it compiles. Required tests: launch, graphics, audio, controller mapping, save/load, suspend/resume interaction and representative game performance.

## BIOS and firmware files

NEXUS will not redistribute copyrighted BIOS dumps or proprietary firmware. It will provide a predictable BIOS directory layout, a scanner for user-supplied files, checksum validation, missing-file reporting and support for legally distributable replacements.

## Build and test sequence

1. Validate repository structure and the upstream lock.
2. Run Buildroot defconfig/olddefconfig and host preflight.
3. Build kernel, rootfs and bootloader candidates in GitHub Actions.
4. Publish experimental images only as CI artifacts with SHA-256 manifests.
5. Identify the actual DRAM and panel revision of the RG40XX H.
6. Test the correct image on a spare microSD card; do not overwrite the user's working card.
7. Promote only after boot, display, audio, controls, Wi-Fi/Bluetooth, HDMI and suspend/resume tests.

## Promotion rule

The newest upstream version is the default target, but only when it is compatible and passes the gates in `configs/upstream-lock.json`. If a newer release breaks H700 support, keep it in a separate experimental lane rather than silently downgrading or mixing components.
