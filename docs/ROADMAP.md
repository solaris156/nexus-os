# Roadmap

## Phase 0 — Repository and build foundation
- [x] Create initial repository structure.
- [x] Add Buildroot external tree.
- [x] Pin initial Buildroot baseline to 2026.11.
- [x] Add NEXUS base identity and diagnostic utility package.
- [x] Add local rootfs build script and GitHub Actions rootfs build.
- [ ] Obtain first successful CI rootfs build and fix any Kconfig/package issues.

## Phase 1 — Hardware audit
- [ ] Identify exact board revision and stock firmware.
- [ ] Identify LPDDR3 vs LPDDR4 DRAM variant.
- [ ] Identify original vs v2 display panel.
- [ ] Extract boot chain, kernel, DTBs and partition map from stock media.
- [ ] Identify Wi-Fi/Bluetooth chipsets and required firmware.
- [ ] Compare mainline and vendor BSP support on the actual device.

## Phase 2 — Minimal boot
- [ ] Pin the selected mainline kernel version and configuration.
- [ ] Integrate the matching RG40XX H DTB.
- [ ] Integrate the correct H700 U-Boot/TF-A DRAM variant.
- [ ] Define and review the SD-card partition layout.
- [ ] Generate a test image for a separate microSD.
- [ ] Verify boot, display, controls and safe shutdown.

## Phase 3 — Core experience
- [ ] Audio, Wi-Fi, Bluetooth and battery.
- [ ] Launcher and Polish localization.
- [ ] Storage management and save handling.
- [ ] Performance, thermal and power profiles.
- [ ] Sleep/resume and HDMI.

## Phase 4 — Gaming
- [ ] RetroArch and core selection.
- [ ] Standalone emulators.
- [ ] PortMaster compatibility.
- [ ] Controller mapping and per-system settings.

## Phase 5 — Maintenance and release
- [ ] Verified update mechanism and rollback.
- [ ] Backup/restore and diagnostics.
- [ ] Reproducible builds and release checksums.
- [ ] Physical-device test matrix and release notes.
