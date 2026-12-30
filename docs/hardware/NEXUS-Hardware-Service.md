# NEXUS Hardware Service — architecture proposal

Status: design proposal; not evidence of physical hardware operation.

## Goals

Provide one hardware-facing service for the RG40XX H (Allwinner H700). The launcher, settings UI and emulators should consume a stable local API instead of independently writing to sysfs, evdev or serial devices.

The first implementation should be read-only wherever possible. Hardware writes must be introduced only after the device node, driver semantics, units, valid ranges and failure behavior have been verified on the physical console.

## Components

- `nexus-hwd`: supervised daemon, device discovery, lifecycle and IPC.
- `libnexus-hw`: versioned client API for the UI and system tools.
- Power manager: battery, charger, AXP2202 telemetry and thermal readings.
- Display manager: DRM connector/mode, panel identity, backlight and brightness.
- Input manager: evdev discovery, gamepad capabilities and hotplug.
- MCU manager: UART transport, protocol implementation, LED and vibration controls.
- Connectivity manager: Wi-Fi, Bluetooth, audio routing and connection state.

## Hardware ownership

- Each physical device node must have one owner at a time.
- UART5 is treated as reserved for the Anbernic MCU in the current working hypothesis. Do not start a Bluetooth HCI transport on UART5 unless physical-board evidence disproves this.
- Bluetooth transport must be selected from verified board data and kernel bindings, not inferred from the Bluetooth chip name alone.
- The daemon must not open a serial device if another process owns it. Report a clear conflict instead.
- No direct experimental writes to UART, GPIO, PWM or power-management sysfs nodes.

## Discovery and data model

Use stable kernel interfaces where available: device-tree compatible strings, sysfs device links, DRM, hwmon, power_supply and evdev capabilities. Avoid hard-coded tty numbering when a stable device path or device-tree alias can be used.

Every reported value should include:
- value and unit;
- source path or subsystem;
- availability and validity;
- timestamp;
- optional hardware/driver identity.

Unknown values must be reported as unavailable, not guessed or converted from undocumented raw numbers.

## IPC

Use a local Unix domain socket with a versioned, documented request/response schema. Start with read-only operations:

- enumerate devices;
- get board and panel identity;
- get battery and charger telemetry;
- get thermal telemetry;
- list display modes and current brightness;
- enumerate input devices and capabilities;
- report service health and ownership conflicts.

Mutating operations should be added later with explicit range checks, authorization and audit logging.

## MCU protocol boundary

The existing Stock OS binary analysis is useful evidence for UART5 usage and candidate command framing, but it does not yet establish a complete, safe protocol. Keep transport and protocol separate:

1. UART transport with exclusive ownership and bounded timeouts.
2. Frame codec with validated length and CRC.
3. Command layer only for commands whose meaning and response have been confirmed.
4. Device capability layer exposed to clients.

Do not infer ACK semantics, retry behavior, motor values or LED command meanings from isolated byte sequences. Unknown commands remain disabled.

## Startup and failure handling

- Start after required kernel device nodes are present.
- Re-discover devices after hotplug or driver rebind.
- Use bounded retries and backoff.
- Never block the UI waiting for hardware.
- If the MCU is unavailable, keep unrelated power, display and input functions operational.
- Log device identity and errors, but do not dump secrets or unbounded binary streams.

## Test strategy

1. Static schema and unit tests.
2. Mock sysfs/evdev/DRM/UART tests.
3. QEMU or CI integration tests where applicable.
4. Physical RG40XX H validation for every hardware-dependent claim.

CI success is not proof that the panel, Bluetooth, MCU, battery telemetry or suspend/resume works on the physical console.

## Open hypotheses

- UART1 is the Bluetooth path and UART5 is the MCU path. This is supported by prior Stock OS observations and the upstream Bluetooth node, but must be verified against the exact board revision and live kernel device tree.
- The two panel variants may require separate DTBs or a verified runtime selection mechanism. Do not claim automatic detection until panel identity is observable and tested.
- AXP2202 sysfs names and units must be read from the running kernel; do not assume undocumented attributes have standard semantics.
