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

## Current controls
- D-pad / arrow keys: navigate.
- A / Enter: open a system or launch a selected game.
- B / Escape: go back (Escape from the home screen exits the launcher).
- START / P: open shutdown confirmation.
- In App Manager: A / Enter installs the selected item; X / R refreshes; P / Y switches between NEXUS packages and PortMaster; B / Escape returns to the launcher.
- A / Y: confirm shutdown; B / N: cancel.

The App Manager browses NEXUS-format HTTPS indexes and includes a PortMaster mode. PortMaster mode delegates catalogue, compatibility checks, port installation and runtimes to the official HarbourMaster backend. Install the official PortMaster bundle separately under /userdata/system/PortMaster. Custom NEXUS indexes are still added with the `nexus-apps repo add` CLI.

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
