# Roadmap

## Phase 0 — Repository and build foundation
- [x] Create initial repository structure.
- [x] Add Buildroot external tree.
- [x] Pin initial Buildroot baseline to 2026.11.
- [x] Add NEXUS base identity and diagnostic utility package.
- [x] Add mainline kernel configuration and RG40XX H panel DTBs.
- [x] Add local build script and GitHub Actions kernel/rootfs build.
- [ ] Obtain first successful kernel + rootfs CI build and fix any issues.

## Phase 1 — Hardware audit
- [ ] Identify exact board revision and stock firmware.
- [ ] Identify LPDDR3 vs LPDDR4 DRAM variant.
- [ ] Identify original vs v2 display panel.
- [ ] Extract boot chain and partition map from stock media.
- [ ] Verify Wi-Fi/Bluetooth chipsets and required firmware.
- [ ] Verify controls, audio codec, battery gauge and suspend/resume.
- [ ] Compare mainline support on the actual device.

## Phase 2 — Boot chain and minimal boot
- [ ] Integrate U-Boot 2026.04 and matching TF-A/SPL DRAM configuration.
- [ ] Build separate LPDDR3 and LPDDR4 bootloader variants.
- [ ] Add boot script, kernel, initramfs/rootfs and correct DTB selection.
- [ ] Define and review the SD-card partition layout.
- [ ] Generate a test image for separate microSD.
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
