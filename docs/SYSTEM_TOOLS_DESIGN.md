# NEXUS OS — System Tools Roadmap

## Goal

Build a compact control centre for saves, storage, diagnostics, networking, and maintenance without turning the default console experience into a desktop distribution.

## Existing baseline

The current project notes describe last-game resume, RetroArch auto save/load state, optional Syncthing scan-on-exit, reversible CPU/GPU profiles, and a suspend helper that depends on kernel deep-suspend support. Treat these as existing integration points to audit, not proof that every feature is fully validated on hardware.

## Proposed modules

### Saves and backup
- Browse save files and state files by system/game.
- Create timestamped backups before bulk operations.
- Optional synchronization with Syncthing.
- Never overwrite a newer save silently.

### Storage
- Show SD card usage and mount status.
- Safely eject/remount secondary storage.
- Explain unsupported or damaged filesystems without destructive repair.

### Diagnostics
- Export a support bundle with kernel version, NEXUS revision, boot logs, device-tree identity, and service status.
- Redact credentials, Wi-Fi secrets, and personal data.
- Display battery, temperature, CPU/GPU load when supported by the kernel.

### Performance and power
- Expose only validated, reversible profiles.
- Do not write undocumented voltage/frequency values.
- Test suspend/resume and battery drain on the physical device.

### Network
- Configure Wi-Fi and Bluetooth through a controller-friendly interface.
- Show connection state and troubleshooting information.
- Keep SSH server disabled by default until access controls are defined.

## Implementation order

1. Audit current scripts and services.
2. Define stable command-line interfaces and structured status output.
3. Add read-only diagnostics and storage views.
4. Add backup and sync workflows.
5. Add controlled power/network settings after hardware validation.

## Acceptance checks

Operations are reversible where possible, failures are visible, user data is protected, and diagnostic bundles do not include secrets.
