# NEXUS App Manager

NEXUS App Manager 0.1.1 contains the NEXUS package manager, SDL2 interface and a launcher for the complete upstream PortMaster GUI.

## Full PortMaster bundle

NEXUS downloads the official, pinned PortMaster-GUI release bundle during the Buildroot build:

- Upstream: https://github.com/PortsMaster/PortMaster-GUI
- Release: 2026.12.16-1557
- Asset: PortMaster.zip
- SHA-256: 08020f6bbe77421d87f32093d5672993c5f5e4f7a24fa9d9ce80b3b883d8c4cf

The upstream bundle contains the Pugwash SDL2 GUI, HarbourMaster, Python libraries, shell launchers, device helpers and bundled utilities. It is not replaced by a NEXUS reimplementation. The archive is verified by Buildroot against the pinned SHA-256.

At first boot, after /userdata is mounted, S03nexus-portmaster copies the complete upstream PortMaster directory into /userdata/system/PortMaster. This keeps PortMaster's mutable configuration and data on the persistent data partition. Existing installations are never overwritten automatically.

The NEXUS launcher has a dedicated PortMaster tile. The App Manager also opens the upstream GUI with P / Y. The launcher wrapper sets the paths and SDL environment for NEXUS:

- Tools and configuration: /userdata/system/PortMaster
- Installed ports and scripts: /userdata/roms/ports
- SDL video/audio: KMSDRM / ALSA
- SDL controller database: the bundled PortMaster database

The full PortMaster GUI can browse the upstream catalogue, inspect port metadata, download/install/uninstall ports, manage runtimes, themes and supported sources. PortMaster's own compatibility metadata remains authoritative; a listed port is not a guarantee of performance on RG40XX H.

## NEXUS package manager

- Read multiple HTTPS NEXUS JSON package indexes.
- Add/remove indexes, refresh, search, install, list, run and remove NEXUS packages.
- Verify archive SHA-256 and every payload file hash.
- Reject unsafe archive paths and links.
- Install only below /userdata/apps/<id>.

The official NEXUS index remains intentionally empty until packages have been built and tested for the target device.

## Commands

PortMaster:
- nexus-portmaster
- nexus-ports status
- nexus-ports gui
- nexus-ports refresh
- nexus-ports list
- nexus-ports runtimes
- nexus-ports install 2048
- nexus-ports remove 2048
- nexus-ports runtime-install <runtime>

NEXUS packages:
- nexus-apps repo list
- nexus-apps repo add <id> <name> <https-index-url>
- nexus-apps repo refresh
- nexus-apps search <query>
- nexus-apps install <id>
- nexus-apps list
- nexus-apps run <id>
- nexus-apps remove-app <id>

## Runtimes and storage

The normal PortMaster.zip release is bundled, not the 633 MB full installer. Runtime archives are downloaded on demand from PortMaster's official runtime sources and stored on userdata. This avoids embedding hundreds of megabytes of runtimes into the root filesystem. Users who want an offline-ready runtime collection can install the required runtimes from the PortMaster GUI.

Some ports require game data files supplied by the user. NEXUS does not bundle commercial game assets or BIOS files.

## Updates and safety

The pinned bundle is updated by changing NEXUS_PORTMASTER_VERSION and the matching SHA-256 in the Buildroot package. Existing user installations are intentionally not overwritten during boot; an explicit migration/update routine with backup and preservation of configuration, themes and runtimes is still needed.

Port packages contain executable scripts. Installing a port trusts its upstream author and release pipeline. NEXUS does not sandbox individual ports. Review requirements and compatibility metadata before installing.
