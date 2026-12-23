# U-Boot H700 package provenance

This package is adapted from the Anbernic H700 U-Boot Buildroot package
maintained in Batocera's public source tree:

https://github.com/batocera-linux/batocera.linux/tree/master/package/batocera/boot/uboot-anbernic-h700

The package recipe, DRAM defconfigs and patch series are retained with
attribution to their upstream maintainers. Review the upstream repository
and each component's license before redistribution.

Components:
- U-Boot v2026.04 (GPL-2.0+)
- Arm Trusted Firmware lts-v2.14.3 (BSD-3-Clause)
- H700 suspend stub at commit 712653d11230b2450061ddb8e25f31e072da7a48
- Batocera H700 integration patches and board configuration

This recipe builds both LPDDR3 and LPDDR4 SPL/U-Boot variants. It does not
identify the DRAM type in the user's handheld automatically.
