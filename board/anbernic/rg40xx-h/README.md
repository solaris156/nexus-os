# Anbernic RG40XX H board notes

This directory is reserved for device-specific boot, kernel, device-tree,
firmware, partition-layout and image-generation configuration.

## Known target (to verify)
- SoC family: Allwinner H700
- CPU: quad-core ARM Cortex-A53
- GPU: Mali-G31 MP2
- RAM: 1 GB (reported specification)
- Display: 640x480 (reported specification)

These are planning assumptions, not a substitute for inspecting the exact
hardware revision and vendor firmware.

## Required before bootable image work
1. Identify exact board revision and panel/controller.
2. Extract and inspect stock boot chain, kernel, DTBs and partition map.
3. Identify Wi-Fi/Bluetooth chipsets and firmware requirements.
4. Verify controls, audio codec, battery gauge and suspend/resume behavior.
5. Select one coherent kernel/bootloader/DTB stack.
6. Document recovery procedure before device testing.

Never write to internal storage. Initial tests must use a separate microSD.
