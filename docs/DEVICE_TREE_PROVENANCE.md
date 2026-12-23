# Device-tree provenance

The RG40XX H DTS files in the NEXUS Buildroot external tree are derived from
public device-tree work maintained by the Batocera and ROCKNIX communities.

Upstream references:
- https://github.com/batocera-linux/batocera.linux/blob/master/board/batocera/allwinner/h700/dts/allwinner/sun50i-h700-anbernic-rg40xx-h.dts
- https://github.com/batocera-linux/batocera.linux/blob/master/board/batocera/allwinner/h700/dts/allwinner/sun50i-h700-anbernic-rg40xx-h-v2-panel.dts
- https://github.com/torvalds/linux/blob/master/arch/arm64/boot/dts/allwinner/sun50i-h700-anbernic-rg35xx-plus.dts

The files retain the upstream SPDX dual-license expression. Review and preserve
the exact upstream copyright and license requirements when modifying or
redistributing these device-tree sources.

The RG40XX H DTS includes the RG35XX Plus base DTS and applies model-specific
joypad, UART, RGB LED and LCD panel settings. The v2-panel DTS changes only
the panel compatible string. The actual panel fitted to a given handheld must
be identified before choosing the DTB.
