# NEXUS system controls — RG40XX H

Imported from the user's own repository `solaris156/rg40xxh-os`, source HEAD `275d4f47055dbaf9b6eb7db4987818f11a76f1e7`.

Imported utilities: `rg40xxh-hotkeyd`, `rg40xxh-volume`, `rg40xxh-hdmi`, `rg40xxh-suspend`, `rg40xxh-killemu`, `rg40xxh-panel` and `rg40xxh-frontend`. The source `shutdown` wrapper is retained for reference but is not installed, to avoid replacing the base system's shutdown command.

## Safety gates

`rg40xxh-firstboot` is excluded because it automatically repartitions and formats the SD card based on fixed partition/device assumptions.

`rg40xxh-update` is excluded because SHA-256 does not authenticate the remote manifest. Signed metadata, rollback protection and atomic update handling are required before OTA can be enabled.

The suspend helper still references the source system's `/etc/init.d/S35wifi`; it is packaged for testing only and must be adapted to NEXUS Wi-Fi service management before binding it to POWER.

The package installs tools but does not enable a service or alter boot configuration automatically. Hardware hotkeys, HDMI udev rules and frontend ownership remain separate integration tasks.

The source README declares project scripts and recipes GPL-2.0-or-later. Embedded upstream components retain their own licenses. No LICENSE file was present at the source repository root during import; verify licensing files before public distribution and run `make legal-info`.
