# NEXUS launcher

The first NEXUS launcher is a native SDL2/KMS application intended for the
640x480 RG40XX H display.

## Current behavior
- Starts directly on DRM/KMS without X11 or Wayland.
- Reads the supported system list from /etc/nexus/systems.conf.
- Scans /userdata/roms/<system-id> for configured ROM extensions.
- Uses SDL game-controller events and keyboard input for development.
- Launches RetroArch with the selected core path when that core exists.
- Provides a basic shutdown confirmation.
- Adds an **Aplikacje** tile that opens the SDL2 NEXUS App Manager.
- Adds a **PortMaster** tile that launches the complete upstream Pugwash GUI through `/usr/bin/nexus-portmaster`.

## Current controls
- D-pad / arrow keys: navigate.
- A / Enter: open a system or launch a selected game.
- B / Escape: go back (Escape from the home screen exits the launcher).
- START / P: open shutdown confirmation.
- In App Manager: A / Enter installs a NEXUS package; X / R refreshes; P / Y launches the full PortMaster GUI; B / Escape returns to the launcher.
- A / Y: confirm shutdown; B / N: cancel.

The official PortMaster GUI and HarbourMaster are bundled from a pinned upstream release. On first boot, after userdata is mounted, the bundle is copied to `/userdata/system/PortMaster`; installed ports live in `/userdata/roms/ports`. The NEXUS wrapper sets XDG and SDL paths for this layout. Existing user installations are not overwritten automatically. Custom NEXUS indexes are still added with the `nexus-apps repo add` CLI.

Controller mappings still require validation on the physical handheld.
Keyboard controls are available for early development.

## Systems currently enabled
- Game Boy / Game Boy Color: Gambatte.
- Game Boy Advance: mGBA.
- Nintendo Entertainment System: FCEUmm.

## ROM directories
- /userdata/roms/gb
- /userdata/roms/gba
- /userdata/roms/nes

Optional Game Boy BIOS files belong in /userdata/bios. The launcher package
contains the system list and UI, while the selected libretro core is launched
by RetroArch. NEXUS does not ship ROMs, BIOS files or copyrighted game content.
