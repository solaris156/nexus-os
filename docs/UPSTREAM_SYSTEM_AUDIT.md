# Upstream system audit for NEXUS OS

Audit date: 2026-12-29. Target hardware: Anbernic RG40XX H / Allwinner H700.
This is a source-selection record, not a claim that upstream firmware can be
installed directly as NEXUS.

## Approved technical reference sources

### RG40XXH-OS (project-owned source)
Repository: https://github.com/solaris156/rg40xxh-os
Use as a primary source for project-owned H700 hardware support, kernel
patches, DTS, boot layout, hotkeys and package recipes. Imported code remains
tracked against the source commit. External components embedded in that repo
keep their original licenses.

### Batocera Linux
Repository: https://github.com/batocera-linux/batocera.linux
Use for Buildroot package recipes, emulator/core packaging, mainline kernel
integration and device-specific patches. Check every patch against the exact
NEXUS kernel version before activation.

### KNULLI
Repository: https://github.com/knulli-cfw/knulli-linux
Use for H700 userspace examples: HDMI hotplug handling, triggerhappy mappings,
brightness/audio helpers, system startup and emulator integration. Its H700
tree contains legacy 4.9.170 kernel modules and firmware payloads; do not copy
those binary modules into the NEXUS mainline Linux 7.3.x image. Port only
reviewed source/configuration pieces and retain their individual notices.

### ROCKNIX
Repository: https://github.com/ROCKNIX/distribution
Use for mainline H700 kernel, DTS, device drivers and hardware enablement.
Treat upstream patch stacks as version-specific; the current NEXUS Linux 7.3.5
baseline must not receive an unverified 7.3.10 or other-version patch series.

## Reference-only sources with licensing restrictions

### spruceOS
Repository: https://github.com/spruceUI/spruceOS
The project supports RG40XX H, but its README says the H700 devices require a
BaseOS TF1 image. The codebase includes useful ideas such as a device-aware
Button Reader, game switcher, power management and network services.
The repository LICENSE is CC BY-NC 4.0, which restricts commercial use and
requires attribution. Do not copy its code into a distributable NEXUS build
unless the intended distribution is confirmed to comply or written permission
is obtained. We may independently implement equivalent functionality.

### NextUI
Repository: https://github.com/pvaibhav/NextUI
Contains H700-specific emulator launch packages and useful frontend concepts.
Its LICENSE is PolyForm Noncommercial 1.0.0. Do not import its code into a
commercial NEXUS distribution without prior written permission. Treat as
reference-only unless permission and attribution requirements are resolved.

### MinUI
Repository: https://github.com/shauninman/MinUI
The repository is archived and lists RG40XX H support as Legacy. Its focused
launcher and resume/suspend design are useful references. No root LICENSE file
was present in the inspected tree, so do not copy code until the applicable
license is confirmed.

## Integration rules

1. Prefer the project-owned RG40XXH-OS code and permissively/free-software
   compatible upstream components for implementation.
2. Keep non-commercial-only projects as reference material unless written
   permission is obtained and the NEXUS distribution model is compatible.
3. Preserve upstream copyright and license files for every imported component.
4. Never import prebuilt kernel modules from a different kernel ABI.
5. Every imported component gets its own NEXUS branch, source commit record,
   static checks and a Buildroot test before integration.
6. Hardware-specific boot, DRAM, panel, power and suspend behavior requires
   physical RG40XX H testing before release.

## Current implementation note

The first component imported from the project-owned RG40XXH-OS source is
component/system-controls. Its automatic partitioning firstboot and
unsigned-metadata OTA updater were intentionally excluded. The package has
passed a Buildroot package build and its component static checks; hardware
activation is still pending.
