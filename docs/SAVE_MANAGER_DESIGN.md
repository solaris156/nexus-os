# NEXUS OS — Save Manager Design

## Goal
Protect game saves and save states, support backups, and optionally synchronize data between devices.

## Scope
- Discover save directories for supported emulators.
- Show saves grouped by platform and game.
- Create timestamped backups.
- Restore selected backups.
- Optional Syncthing integration.
- Detect conflicts before replacing newer files.

## Safety rules
- Never overwrite a save silently.
- Preserve original file names and emulator directory structure.
- Create a backup before restore or bulk synchronization.
- Distinguish battery saves from emulator save states.
- Exclude ROMs, BIOS files, credentials, and unrelated user files from sync by default.

## Implementation stages
1. Audit current RetroArch and PPSSPP save paths.
2. Define emulator-specific save location metadata.
3. Implement read-only inventory.
4. Add local backup and restore with checksums.
5. Add optional Syncthing profiles and conflict handling.

## Acceptance
A user can identify, back up, and restore saves without modifying ROMs; interrupted operations leave recoverable files and clear logs.
