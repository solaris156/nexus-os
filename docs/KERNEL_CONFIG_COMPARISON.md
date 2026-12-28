# RG40XX H kernel configuration comparison

Comparison date: 2026-12-29.
Both full kernel configurations identify Linux 7.3.5 and target the Allwinner
H700. The source is `solaris156/rg40xxh-os` at
`275d4f47055dbaf9b6eb7db4987818f11a76f1e7`; the NEXUS side is the
`component/kernel-h700` branch.

## Result

Of 110 selected symbols covering DRM/Panfrost, H700 display, Wi-Fi, Bluetooth,
zram, input, filesystems and CPU-frequency behavior, 100 have identical
values. Ten differ:

| Symbol | RG40XXH-OS | NEXUS |
|---|---:|---:|
| `CONFIG_ZSMALLOC` | module | built-in |
| `CONFIG_ZRAM_BACKEND_LZ4` | enabled | not set |
| `CONFIG_ZRAM_BACKEND_LZ4HC` | enabled | not set |
| `CONFIG_ZRAM_BACKEND_ZSTD` | enabled | not set |
| `CONFIG_ZRAM_MULTI_COMP` | enabled | not set |
| `CONFIG_DRM_GEM_SHMEM_HELPER` | module | built-in |
| `CONFIG_DRM_SCHED` | module | built-in |
| `CONFIG_DRM_PANFROST` | module | built-in |
| `CONFIG_EXFAT_FS` | built-in | module |
| `CONFIG_SQUASHFS_FILE_CACHE` | enabled | not set |

The comparison includes full generated `.config` files, not just fragments.
The source configuration is generated with a different toolchain than the
NEXUS Buildroot configuration, so the exact generated files must not be copied
over one another. Both full configurations currently set `CONFIG_ZRAM=m` and the default compressor
string to `lzo-rle`; the source fragment's LZ4 preference does not survive into
its generated full `.config`. The differing backend flags therefore do not by
themselves prove that the source image is using LZ4 at runtime. The
module/built-in distinctions can affect initramfs, module-loading and boot
ordering.

## Interpretation and next steps

- NEXUS already has the core H700 display, Panfrost, Wi-Fi, Bluetooth and input
  options aligned with the source configuration in the selected symbol set.
- ZRAM compression backends are the clearest functional gap. Before changing
  them, check the Linux 7.3.5 Kconfig dependencies and the userspace zram
  startup configuration. Do not copy the full zram fragment blindly.
- NEXUS builds Panfrost and DRM helpers in-kernel while the reference config
  builds them as modules. Keep the NEXUS choice unless module loading or memory
  measurements show a concrete reason to change it.
- NEXUS has exFAT as a module, while the reference has it built-in. Verify the
  module is included and available before mounting the ROMS/data partition.
- `CONFIG_SQUASHFS_FILE_CACHE` is absent in NEXUS. Determine whether the
  kernel option exists and whether it is useful for the PortMaster image
  layout before enabling it.
- Do not change the active kernel config until `olddefconfig`, config-diff,
  full kernel build and SD boot tests all pass.

This audit is a comparison record, not a config migration. It does not activate
the Linux 7.3.10 reference patch stack.
