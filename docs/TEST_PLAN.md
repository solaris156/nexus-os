# Test plan

## Safety
- Use a separate microSD card.
- Do not flash internal storage.
- Keep an untouched stock card and documented recovery route.
- Verify image checksum before writing.
- Stop testing if power, temperature or storage behavior is abnormal.

## Boot and basic operation
- Cold boot and reboot.
- Display, rotation, brightness and sleep.
- D-pad, buttons, analog sticks and hotkeys.
- Audio speaker and headphone output.
- Battery reporting, charging and shutdown.

## Connectivity
- Wi-Fi scan, connect, reconnect and suspend/resume.
- Bluetooth discovery, pairing and reconnect.
- Verify optional remote services remain disabled by default.

## Gaming
- Launch/exit each supported emulator, including PPSSPP standalone for PSP titles.
- Save states and in-game saves.
- Controller mapping.
- Frame pacing, audio latency and thermal behavior.
- PortMaster title compatibility.

## Updates and recovery
- Interrupted update simulation on test media.
- Checksum/signature validation.
- Backup and restore user data.
- Recovery from a failed system partition.
