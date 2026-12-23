# Roadmap

## Phase 0 — Repository and host setup
- [x] Create initial repository structure.
- [x] Add preliminary Buildroot external tree.
- [ ] Set up Ubuntu x86_64 build VM.
- [ ] Pin Buildroot version and toolchain inputs.

## Phase 1 — Hardware audit
- [ ] Identify board revision and stock firmware.
- [ ] Extract boot chain, kernel, DTBs and partition map.
- [ ] Identify peripherals and required firmware.
- [ ] Compare candidate BSP and mainline stacks.

## Phase 2 — Minimal boot
- [ ] Build minimal root filesystem.
- [ ] Integrate selected kernel/DTB/bootloader.
- [ ] Generate image for separate microSD.
- [ ] Verify boot, display, controls and shutdown.

## Phase 3 — Core experience
- [ ] Audio, Wi-Fi, Bluetooth and battery.
- [ ] Launcher and Polish localization.
- [ ] Storage management and save handling.
- [ ] Performance and power profiles.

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
