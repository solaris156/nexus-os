# U-Boot H700 package provenance

This package is adapted from the Anbernic H700 U-Boot Buildroot package
maintained in Batocera's public source tree:

https://github.com/batocera-linux/batocera.linux/tree/master/package/batocera/boot/uboot-anbernic-h700

The package recipe, DRAM defconfigs and patch series are retained with
attribution to their upstream maintainers. Review the upstream repository
and each component's license before redistribution.

Components:
- U-Boot v2026.01 (GPL-2.0+; version pinned in `nexus-uboot-h700.mk`)
- Arm Trusted Firmware lts-v2.14.3 (BSD-3-Clause)
- H700 suspend stub at commit 712653d11230b2450061ddb8e25f31e072da7a48
- Batocera H700 integration patches and board configuration

The base U-Boot version v2026.01 matches the H700 loader package pinned by PaperPlaneOS at commit `0ea4e485c7ed91df84a8af4f9077f150ef0f0199` (their published GitHub archive SHA-256: `03bb43c58d2343ee48dd191e0f181f0108425b179d84519add3a977071c3f654`). NEXUS currently builds one universal SPL from the LPDDR4 defconfig plus its H700 fragment; its DRAM-detection behavior is implemented by the PaperPlane-derived strap patch and must be confirmed by the U-Boot build and hardware tests.

The `0004-suspend-stub-build-against-u-boot-2026.04.patch` is a Batocera compatibility patch applied to the separately pinned suspend-stub source. Its title reflects the upstream Batocera build, not the NEXUS U-Boot version. CI must continue to verify that this patch is compatible with NEXUS U-Boot v2026.01.


## PaperPlaneOS v0.2.0 H700 U-Boot imports

Source release: `PaperPlaneOS/paperplane v0.2.0`, annotated tag commit
`0ea4e485c7ed91df84a8af4f9077f150ef0f0199`.

The PaperPlane H700 loader and NEXUS both pin U-Boot `v2026.01`. The
following five read-only boot-stage patches are enabled in the NEXUS package,
in PaperPlane's required order:

1. `2001-boot-stage-marks-from-spl-to-the-kernel.patch`
2. `2002-boot-stage-marks-made-before-board_init_r.patch`
3. `2006-initcall-durations-and-jump-mark.patch`
4. `2011-marks-per-fit-image-serial-split-heap-peak.patch`
5. `2012-axp717-rail-registers-read-at-spl-exit.patch`

They add SPL/bootloader timing marks, FIT image load marks, initcall timing,
heap peak reporting and read-only AXP717 rail snapshots. They do not change
DRAM training values, panel power, clock rates or PMIC rails. Bootstage FDT
records use the dedicated `0x4fb00000` 4 KiB stash between the standard H700
FDT and script load areas. The serial console is not silenced.

The remaining PaperPlane loader patches are preserved under
`paperplane-candidates/` and are deliberately not active:

- `2003` silences SPL/U-Boot output; rejected for now because it hides early
  boot diagnostics on an unvalidated NEXUS image.
- `2004` changes kernel load/unpack addresses based on PaperPlane's exact
  memory map; requires separate verification against NEXUS extlinux load
  addresses and RAM layout.
- `2005` changes U-Boot LZ4 copy operations; needs decompression equivalence
  testing on the NEXUS build.
- `2007` and `2008` change instruction-cache sequencing in SPL/U-Boot; kept
  out of the boot path until board-level cold-boot and suspend tests.
- `2009` changes pre-relocation driver-model scanning; kept out until the
  NEXUS U-Boot device-model requirements are audited.
- `2010` changes overlapping memmove implementation; requires a dedicated
  host equivalence test and U-Boot build check.

Compatibility status: source baseline matches U-Boot v2026.01 exactly;
Buildroot patch application and compilation on the NEXUS package are the
next CI gate. These patches are not considered hardware-validated until
cold boot, warm reboot, both DRAM types, both panels and suspend/resume pass
on an RG40XX H.
