# Component branch model

NEXUS OS is developed as independently reviewable components. Component branches are based on `develop`; they are not merged directly into `main`.

## Hardware

| Branch | Scope |
|---|---|
| `component/kernel-h700` | Linux H700 kernel, patch series, kernel configuration and strict patch validation |
| `component/uboot-h700` | U-Boot, ATF, DRAM/LPDDR boot support and NEXUS U-Boot package |
| `component/device-tree-h700` | RG40XX H DTS and panel V1/V2 definitions |
| `component/boot-layout` | SD image layout, partitions, genimage and extlinux |

## System and applications

| Branch | Scope |
|---|---|
| `component/nexus-base` | First boot, persistent data, locale, Wi-Fi helpers and base diagnostics |
| `component/nexus-launcher` | NEXUS Launcher and startup integration |
| `component/app-manager` | NEXUS App Manager, app/port installation and repository metadata |
| `component/network-services` | Syncthing, aria2, rclone, File Browser and yt-dlp package recipes |
| `component/retroarch` | RetroArch package and configuration |
| `component/libretro-cores` | Libretro core recipes |
| `component/ppsspp` | PPSSPP package |
| `component/portmaster` | PortMaster integration |
| `component/emulator-catalog` | Emulator inventory, compatibility matrix and catalog tests |

## CI model

Each component branch has its own `.github/workflows/component-ci.yml`. It runs on pushes, pull requests and manual dispatch, and performs checks relevant to that component: required source/config files, DTS/boot-layout inputs, package recipe presence, shell syntax, hash-file formatting or emulator catalog JSON validity.

The kernel branch also retains `validate-rg40xxh-patchset.yml`, which downloads the pinned Linux 7.3.10 source archive, verifies its SHA-256 and applies the imported patch series with zero fuzz. This is separate from the lighter kernel-input check.

The repository-wide `validate.yml` continues to run structural validation and repository-catalog checks. The full Buildroot image workflow is separate and is not triggered by pushes to component branches; it remains an integration/build job.

A passing component CI confirms only the checks actually run by that workflow. It does not prove a package compiles in the complete Buildroot image or that hardware works on a physical RG40XX H.

## Integration rules

1. Keep work and commits inside the relevant component branch.
2. Run the component's tests before proposing integration.
3. Create a dedicated pull request from the component branch into `develop` or the designated integration branch.
4. Do not merge a component into `main` directly.
5. The hardware reference import branch `integration/rg40xxh-hardware-layer` remains an aggregate audit snapshot; it is not the permanent home for component development.
6. Components that do not yet exist as working code get a branch only when implementation starts. Do not create empty placeholder branches.
7. A component passing CI is not proof of physical hardware compatibility. Kernel, bootloader, DRAM, panel and SD layout still require testing on the RG40XX H.

## Current baseline

All component branches were created from NEXUS OS `develop` at commit
`29773122a96bb25b417df1bad7f2b3546dda4cd6`. The kernel component subsequently
received the isolated patch-validation workflow and the checksum parser fix.
