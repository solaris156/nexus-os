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

## Current controls
- D-pad / arrow keys: navigate.
- A / Enter: open a system or launch a selected game.
- B / Escape: go back (Escape from the home screen exits the launcher).
- START / P: open shutdown confirmation.
- A / Y: confirm shutdown; B / N: cancel.

Controller mappings still require validation on the physical handheld.
Keyboard controls are available for early development.

## ROM directories
- /userdata/roms/gb
- /userdata/roms/gba
- /userdata/roms/nes
- /userdata/roms/snes
- /userdata/roms/megadrive
- /userdata/roms/psx

The launcher package contains the system list and UI, but libretro core
packages and BIOS files are not included yet. A system can show its ROMs
before its emulator core is available; launch then displays a missing-core
message rather than pretending the game can run.
