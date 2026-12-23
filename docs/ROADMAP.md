# Roadmap

## Phase 0 — Repository and build foundation
- [x] Create initial repository structure.
- [x] Add Buildroot external tree and base utilities.
- [x] Pin Buildroot 2026.11 and Bootlin AArch64 toolchain.
- [x] Add mainline Linux 7.3.5 config and pinned H700 patch series.
- [x] Add RG40XX H standard and v2-panel DTBs.
- [x] Add U-Boot/TF-A with LPDDR3 and LPDDR4 variants.
- [x] Add experimental SD image layout and persistent userdata partition.
- [x] Add Panfrost/Mesa and SDL2 KMSDRM stack.
- [x] Add RTL8821CS firmware, Wi-Fi and Bluetooth userland.
- [x] Add ALSA tools and initial Wi-Fi management scripts.
- [x] Add first SDL2 launcher prototype.
- [x] Add RetroArch KMS/DRM + OpenGL ES package.
- [x] Add Gambatte and FCEUmm libretro cores.
- [ ] Obtain successful end-to-end CI build and fix package/build issues.

## Phase 1 — Hardware audit
- [ ] Identify exact board revision and stock firmware.
- [ ] Identify LPDDR3 vs LPDDR4 DRAM variant.
- [ ] Identify original vs v2 display panel.
- [ ] Verify SD card enumeration and root partition path.
- [ ] Verify Wi-Fi/Bluetooth chipsets and firmware on the actual unit.
- [ ] Verify controls, audio codec, battery gauge and suspend/resume.

## Phase 2 — Physical bring-up
- [ ] Test the matching DRAM image on a separate microSD.
- [ ] Verify bootloader, kernel, display and panel selection.
- [ ] Verify controls, audio and safe shutdown.
- [ ] Verify battery, charging, thermal behavior and sleep/resume.
- [ ] Verify Wi-Fi and Bluetooth pairing.
- [ ] Record boot logs and fix device-specific issues.

## Phase 3 — Gaming experience
- [ ] Package additional libretro cores (GBA, SNES, PS1 and other systems).
- [ ] Add emulator launch configuration and BIOS checks.
- [ ] Improve launcher navigation, themes, metadata and favorites.
- [ ] Add PortMaster after dependency and ABI audit.
- [ ] Add controller mapping and per-system settings.

## Phase 4 — Maintenance and release
- [ ] Verified update mechanism and rollback.
- [ ] Backup/restore and diagnostics.
- [ ] Expand userdata partition to fill larger microSD cards.
- [ ] Reproducible builds and release checksums.
- [ ] Physical-device test matrix and release notes.
