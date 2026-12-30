# NEXUS OS — Network Design

## Goal
Provide controller-friendly Wi-Fi and Bluetooth networking without exposing unnecessary services.

## Scope
- Wi-Fi connection and saved-network management.
- Bluetooth pairing and device removal.
- Optional Syncthing integration.
- RetroArch netplay configuration.
- Optional SSH server, disabled by default until access policy is defined.
- Network diagnostics and clear connection status.

## Security
- Never show or log Wi-Fi passwords.
- Store credentials using the system's protected configuration mechanism.
- Keep inbound services disabled by default.
- Require explicit user action before enabling remote access.
- Do not include secrets in support bundles.

## Implementation stages
1. Audit current kernel drivers, firmware, BlueZ and network packages.
2. Confirm Wi-Fi chipset and driver on RG40XX H.
3. Define service ownership and startup ordering.
4. Add Wi-Fi and Bluetooth screens to the hybrid launcher.
5. Add Syncthing and netplay as optional modules.
6. Add diagnostics for DNS, gateway, and connectivity.

## Acceptance
Network services recover after suspend/resume, credentials remain private, and loss of connectivity never blocks offline game use.
