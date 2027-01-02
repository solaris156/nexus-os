# NEXUS RetroArch mode compatibility

This package implements the persistent settings keys used by Stock OS Mod.

| NEXUS command | Stored value | Meaning |
|---|---|---|
| `nexus-retroarch-mode player` | `ra.mode=0` | Player Mode |
| `nexus-retroarch-mode expert` | `ra.mode=1` | Expert Mode |
| `nexus-retroarch-mode open` | `ra.mode=2` | Open Mode compatibility |
| `nexus-retroarch-mode config-modified` | `ra.cfg=0` | Modification mode |
| `nexus-retroarch-mode config-original` | `ra.cfg=1` | Original configuration mode |

**Important:** Player/Expert selection (`ra.mode`) is separate from the
configuration-file policy (`ra.cfg`). The command writes only
`/userdata/system/retroarch/system.cfg`, atomically, and preserves unrelated
settings. It never edits `retroarch.cfg`, BIOS files, save files or save states.

The mode values are taken from Stock OS Mod's English labels:
0 = Player, 1 = Expert, 2 = Open. Do not assume the numeric values mean
Player=1 and Expert=2.


The NEXUS launcher also exposes a dedicated **Ustawienia RetroArch** screen.
Use D-pad Up/Down to select Player/Expert or the separate configuration-file
policy; use Left/Right/A to change the selected option and B/Esc to return.
The setting screen calls the mode helper and does not edit RetroArch's own cfg.
