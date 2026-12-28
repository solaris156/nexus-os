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
