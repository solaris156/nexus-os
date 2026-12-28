# Import audit: RG40XX H system controls

Source: `solaris156/rg40xxh-os`, branch `main`, commit `275d4f47055dbaf9b6eb7db4987818f11a76f1e7`.

Imported to the isolated `component/system-controls` branch as `nexus-system-controls`. This is the user's own source project.

Safety decisions:
- `rg40xxh-firstboot` excluded: destructive automatic partition/format logic.
- `rg40xxh-update` excluded: no cryptographic authentication of metadata.
- Suspend helper is build-test only; its Wi-Fi service path needs NEXUS adaptation.
- Hotkey daemon is installed but not enabled as a service.
- The source shutdown wrapper is retained for reference but not installed; it must not shadow the base system's shutdown command.
- Panel helper makes a backup before writing, but still needs hardware validation.

The package does not repartition disks, update firmware, modify U-Boot, or start a daemon automatically.
