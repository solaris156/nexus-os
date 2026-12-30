# NEXUS OS — Audio Subsystem Design

## Goal
Deliver reliable speaker, headphone, and Bluetooth audio on RG40XX H.

## Existing configuration reference
The current Buildroot defconfig enables ALSA, BlueZ, PipeWire, WirePlumber, SBC, and RTL88xx Bluetooth firmware. This package selection requires validation on the actual device and should not be treated as proof that every audio route works.

## Scope
- ALSA device discovery and mixer controls.
- Built-in speaker and wired headphone output.
- Bluetooth pairing, reconnect, and audio profiles.
- Volume control available from launcher and in-game overlay.
- Emulator audio latency and sample-rate behaviour.
- Clear fallback when PipeWire or Bluetooth services fail.

## Implementation stages
1. Capture ALSA cards, controls, kernel audio devices, and service status on target hardware.
2. Verify wired and speaker routing with ALSA before layering higher-level services.
3. Validate PipeWire/WirePlumber and BlueZ integration.
4. Add controller-friendly output selection and volume UI.
5. Measure emulator latency, crackle, and reconnect behaviour.

## Acceptance
Cold boot and resume preserve working audio; switching outputs does not crash the launcher; Bluetooth failure does not disable wired or speaker audio.

## Open issues
Confirm codec, mixer routing, headphone detection, and actual Bluetooth controller/firmware behaviour on the target board.
