# Device-tree and kernel patch provenance

The RG40XX H DTS files in the NEXUS Buildroot external tree are derived from
public device-tree work maintained by the Batocera and ROCKNIX communities.

The kernel configuration, common H700 patch series and additional fragment
are pinned to Batocera repository commit:
9d095092efac5fcda7478e77b3becdba81a01006

The active NEXUS defconfig contains 48 immutable kernel patch URLs. Three
patch candidates previously reported as non-applicable to the selected clean
kernel tree (0154, 0159 and 0162) are excluded. The complete active series
still requires an end-to-end application test against a clean Linux 7.3.5 tree.

Upstream references:
- https://github.com/batocera-linux/batocera.linux/tree/9d095092efac5fcda7478e77b3becdba81a01006/board/batocera/allwinner/h700
- https://github.com/batocera-linux/batocera.linux/blob/9d095092efac5fcda7478e77b3becdba81a01006/configs/batocera-h700.board
- https://github.com/torvalds/linux/blob/master/arch/arm64/boot/dts/allwinner/sun50i-h700-anbernic-rg35xx-plus.dts

The RG40XX H DTS includes the RG35XX Plus base DTS and applies model-specific
joypad, UART, RGB LED and LCD panel settings. The v2-panel DTS changes only
the panel compatible string. The actual panel fitted to a given handheld must
be identified before choosing the DTB.

The files retain their upstream SPDX dual-license expression. Review and
preserve exact upstream copyright and license requirements when modifying
or redistributing these sources and patches.
