# NEXUS OS — Application Store Design

## Goal

Provide a small, auditable application catalogue suitable for a resource-constrained handheld. This is an application manager, not an unrestricted package repository.

## Existing baseline

The current Buildroot configuration enables the NEXUS application manager and PortMaster integration. The image is built from Buildroot, so the store must distinguish immutable system packages from user-installed content.

## Initial capabilities

- Catalogue of supported applications and ports.
- Install, update, and remove user-space applications where packaging permits.
- Show version, source, license, target architecture, and storage requirements.
- Verify downloaded files with SHA256 before installation.
- Keep installation logs and report failures clearly.
- Support offline/local package sources from SD card.
- Provide rollback or recovery guidance for failed updates.

## Security and reliability

- Use signed metadata or a trusted manifest; checksum alone does not establish publisher authenticity.
- Never run downloaded install scripts as root without an explicit, reviewed package mechanism.
- Separate user data from application binaries.
- Do not bundle ROMs, BIOS files, or other copyrighted game content.
- Keep system-critical updates outside the first store milestone.

## Milestones

1. Define a versioned catalogue schema.
2. Add read-only catalogue browsing to the launcher.
3. Implement safe download and checksum verification.
4. Add install/update/remove for a narrow set of user-space packages.
5. Add offline import and clear recovery behaviour.

## Acceptance checks

Invalid checksums are rejected, unsupported architectures are blocked, interrupted installs leave recoverable state, and the launcher remains usable when the catalogue is unavailable.
