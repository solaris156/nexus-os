# RG40XXH hardware reference import

This directory preserves the hardware patch series and reference files from
`solaris156/rg40xxh-os` for controlled integration into NEXUS OS.

## Source pin

- Repository: https://github.com/solaris156/rg40xxh-os
- Source branch at import: `main`
- Source commit observed during audit: `251951f78968ead3b7509a18c3f9c937c9c564d2`
- Buildroot: `2026.11`
- Kernel archive: `linux-7.3.10.tar.xz`
- Kernel SHA-256: `42d0e97a7573f377b98f372b69a71c4e7551c9694937917134f076d4961030a1`

## Imported files

- `patches/linux/*.patch`: complete Linux/H700 patch series from the source tree, including the final warning-only patch.
- `patches/uboot/*.patch`: two U-Boot patches for H700 boot and LPDDR3/LPDDR4 defconfigs.
- `linux.config` and `linux-fragment.config`: source kernel configuration snapshot and fragment.
- `dts/*.dts`: RG40XX H base and V2 panel device trees.
- `genimage.cfg` and `extlinux.conf`: reference SD layout and boot configuration.
- `linux.hash` and `uboot.hash`: upstream source checksums.

## Audit findings and restrictions

1. The source Buildroot defconfig declares Linux 7.3.10, but the imported
   `linux.config` header says `Linux/arm64 7.3.5`. This snapshot is retained
   for comparison only. It must pass `olddefconfig` and config-diff review
   before becoming NEXUS's active kernel config.
2. The source defconfig sets a default root password (`rg40xxh`). That
   defconfig was deliberately not imported. NEXUS must not ship a shared
   default root password.
3. The source's U-Boot/ATF and genimage layout are reference material only.
   DRAM type, panel revision, boot offsets, and partition layout require
   validation against the actual RG40XX H hardware before any image is
   considered flashable.
4. This import does not switch NEXUS from Linux 7.3.5 to 7.3.10 and does not
   activate the imported U-Boot patches. It is an isolated, reviewable source
   snapshot pending CI validation.
5. Review upstream licenses and attribution for every patch and component
   before redistributing a release image.

## Validation

Run `scripts/validate-rg40xxh-patchset.sh` to verify the kernel archive
checksum and apply every imported Linux patch in filename order with zero
fuzz. This is a patch-application test, not a full kernel build or hardware test.
