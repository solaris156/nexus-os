# NEXUS OS — Recovery Design

## Goal
Provide a safe recovery path for failed updates, damaged configuration, and boot problems on RG40XX H.

## Design principles
- Recovery must work without the normal launcher.
- User ROMs, saves, and configuration must not be erased by routine recovery.
- Destructive actions require an explicit confirmation and a clear explanation.
- Recovery operations must be logged where writable storage is available.

## Proposed capabilities
1. Recovery boot entry and minimal recovery userspace.
2. Read-only diagnostics for boot partitions and root filesystem.
3. Backup and restore of user configuration.
4. Verification of system image and update metadata.
5. Rollback to a known-good system slot when A/B boot support is present.
6. Safe factory-reset option that preserves user data by default.

## Implementation stages
- Audit current bootloader, partition layout, bootctl, and A/B scripts.
- Document actual partition map and failure modes.
- Define recovery state machine and data-preservation rules.
- Implement diagnostics before any repair/write operations.
- Add rollback only after verifying boot-slot metadata and power-loss behaviour.

## Acceptance
Recovery starts independently of the main launcher, never silently formats user data, and reports exactly which operation succeeded or failed.

## Open issues
Partition layout, bootloader recovery entry, and A/B implementation must be confirmed from repository code and device tests before implementation.
