# Component branch model

NEXUS OS is developed as independently reviewable components. Component branches are based on `develop`; they are not merged directly into `main`.

## Hardware

| Branch | Scope |
|---|---|
| `component/kernel-h700` | Linux H700 kernel, patch series, kernel configuration and strict patch validation |
| `component/uboot-h700` | U-Boot, ATF, DRAM/LPDDR boot support and NEXUS U-Boot package |
| `component/device-tree-h700` | RG40XX H DTS and panel V1/V2 definitions |
| `component/boot-layout` | SD image layout, partitions, genimage and extlinux |
| `component/gamepad-h700` | ROCKNIX single-ADC H700 joypad kernel module and its required adc-keys export patch |

## System and applications

| Branch | Scope |
|---|---|
| `component/nexus-base` | First boot, persistent data, locale, Wi-Fi helpers and base diagnostics |
| `component/nexus-launcher` | NEXUS Launcher and startup integration |
| `component/app-manager` | NEXUS App Manager, app/port installation and repository metadata |
| `component/network-services` | Syncthing, aria2, rclone, File Browser and yt-dlp package recipes |
| `component/system-controls` | RG40XX H hotkeys, volume, HDMI, suspend, panel and frontend helpers imported from project-owned RG40XXH-OS |
| `component/retroarch` | RetroArch package and configuration |
| `component/libretro-cores` | Libretro core recipes and the 40-entry pinned catalog; six cores now have NEXUS recipes |
| `component/ppsspp` | PPSSPP package |
| `component/portmaster` | PortMaster integration |
| `component/emulator-catalog` | Emulator inventory, compatibility matrix and catalog tests |

## CI model

Each component branch has its own `.github/workflows/component-ci.yml` for fast static checks and `.github/workflows/component-build.yml` for a component-specific build test. Package branches configure the pinned Buildroot 2026.11 tree and build only their selected package(s), not the full root filesystem. Network-service packages are enabled only inside their isolated CI build. Device-tree CI extracts the configured kernel source and compiles both RG40XX H DTS files; boot-layout CI builds host image tools and exercises the production image assembly script with synthetic inputs. Emulator-catalog CI validates the metadata because it is not a compilable package.

The kernel branch also builds the currently selected NEXUS Linux 7.3.5 configuration. The separately imported Linux 7.3.10 patchset is tested in strict zero-fuzz mode, but is not yet activated in the system build. This distinction is intentional until the kernel version/config migration is audited.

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

## First isolated build results

The initial component build workflows are being used to find and fix real recipe/build issues. Confirmed successful runs:

- `component/nexus-base`: Buildroot package `nexus-base` compiled and installed successfully (Actions run `52402406352`).
- `component/boot-layout`: host image tools compiled; the production image assembly script created synthetic LPDDR3 and LPDDR4 image candidates (run `52402455204`). These are test fixtures, not flashable firmware.
- `component/emulator-catalog`: JSON schema-shape, unique IDs, category references and status values validated (run `52402461305`).
- `component/system-controls`: package `nexus-system-controls` compiled and installed successfully (run `52405660877`); after removing the source shutdown wrapper from installation, shell syntax and component checks passed again (run `52408358300`). The repeat Buildroot run is in progress (run `52408358409`).
- `component/libretro-cores`: imported the project-owned 40-entry pinned libretro core catalog, retained the source generator for provenance, and added a non-destructive NEXUS catalog validator. Six cores now have NEXUS recipes: FCEUmm, Gambatte, mGBA, Nestopia, QuickNES and Fuse. The other 34 remain candidates until each recipe, license, dependencies and H700 performance are audited. The original generator is not run unmodified because its output paths and package names target the source repository rather than NEXUS. Static CI passed on the six-core update (run `52407197590`); all six Buildroot packages compiled and installed successfully (run `52407197581`).
- `component/gamepad-h700`: added the pinned ROCKNIX single-ADC H700 driver and the kernel patch exporting `joypad_input_g`. Static checks passed on the initial commit (run `52406755418`). Buildroot is compiling Linux 7.3.5 with only the required patch, then building the module; the final patch-exact rerun is queued (run `52406755467`). The module remains disabled in the default image pending DTS and physical-control tests.

Issues found and corrected; the corresponding retests are running:

- Libretro FCEUmm/Gambatte recipes passed `CFLAGS`, `CXXFLAGS` and `LDFLAGS` as make command-line variables, which prevented the upstream Makefile from appending required platform defines. The recipes now pass these flags through the environment.
- Syncthing, File Browser, yt-dlp and rclone custom extract commands used the global download directory instead of Buildroot's per-package `<PACKAGE>_DL_DIR`. The paths were corrected. The network-services build then confirmed Syncthing, File Browser and yt-dlp pass; rclone exposed a missing `host-unzip` dependency, which was added.
- The first DTS smoke test called `dtc` directly on a source using C-preprocessor `#include`. The workflow now preprocesses the DTS with the kernel include paths before invoking `dtc`.
- Buildroot 2026.11 does not provide a `host-unzip` package target in this configuration. rclone and PortMaster now use Buildroot's `$(UNZIP)` helper and their package-specific download directories instead of depending on `host-unzip`.
- The mGBA core compiled, but its CMake install rule expanded a relative `LIBRETRO_LIBDIR` to an absolute build-directory path. The recipe now installs only `mgba_libretro.so` directly into `/usr/lib/libretro`.

A green result is recorded only after the current workflow run completes successfully. The active Linux 7.3.5 Buildroot configuration also exposed a real patch mismatch: the configured Batocera `0002-rg35xx-enable-HDMI-LCD.patch` fails two hunks in `drivers/gpu/drm/sun4i/sun8i_mixer.c`. The kernel component workflow therefore separates a baseline Linux 7.3.5 compile (without that incompatible patch stack) from the strict Linux 7.3.10 reference patch test. The vendor patch stack must be reconciled before a full patched-kernel build can be called successful.

The upstream source and license audit is recorded in `docs/UPSTREAM_SYSTEM_AUDIT.md`. It identifies which projects are suitable implementation sources, which are reference-only because of non-commercial licensing, and which legacy binaries must not be copied across kernel ABIs. The full Linux 7.3.5 config comparison is recorded in `docs/KERNEL_CONFIG_COMPARISON.md`; 100 of 110 selected H700 symbols match, and no config migration has been activated.

The first device-tree smoke test exposed missing `joypad`, `leds` and `panel` labels because the test compiled the NEXUS overlay against an unpatched kernel source tree. The isolated retest now applies the pinned Batocera H700 prerequisites 0140, 0150 and 0153 with zero fuzz before compiling the DTS files (run `52407991105`, in progress). The patch list is not enabled in the production defconfig.

The gamepad branch imports the ROCKNIX H700 single-ADC module and its adc-keys export patch. Static validation passed on the prior commit; validation for the latest commit is queued (run `52408404333`). The patched Linux 7.3.5 plus module Buildroot job is queued (run `52408404345`), so no successful kernel-plus-module build is recorded yet. The module remains disabled until the DTS prerequisite test and physical controller tests pass.

The remaining kernel/U-Boot retests must finish before those components can be considered build-validated.
