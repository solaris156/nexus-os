# Roadmap

## Phase 0 — Repository and build foundation
- [x] Create initial repository structure.
- [x] Add Buildroot external tree and base utilities.
- [x] Pin Buildroot 2026.11.
- [x] Add mainline Linux 7.3.5 configuration and RG40XX H panel DTBs.
- [x] Add H700 U-Boot/TF-A integration with LPDDR3 and LPDDR4 variants.
- [x] Add experimental SD image assembly for both DRAM variants.
- [ ] Obtain a successful end-to-end CI build and resolve any package issues.

## Phase 1 — Hardware audit
- [ ] Identify exact board revision and stock firmware.
- [ ] Identify LPDDR3 vs LPDDR4 DRAM variant.
- [ ] Identify original vs v2 display panel.
- [ ] Extract boot chain and partition map from stock media.
- [ ] Verify Wi-Fi/Bluetooth chipsets and required firmware.
- [ ] Verify controls, audio codec, battery gauge and suspend/resume.

## Phase 2 — Physical bring-up
- [ ] Test the matching DRAM image on a separate microSD.
- [ ] Verify bootloader, kernel, display and panel selection.
- [ ] Verify controls, audio and safe shutdown.
- [ ] Verify battery, charging, thermal behavior and sleep/resume.
- [ ] Verify Wi-Fi and Bluetooth firmware/drivers.
- [ ] Record boot logs and fix device-specific issues.

## Phase 3 — Core experience
- [ ] Launcher and Polish localization.
- [ ] Storage management and save handling.
- [ ] Performance and power profiles.
- [ ] HDMI and suspend/resume refinements.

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
