# Licensing and third-party components

NEXUS OS aggregates software under multiple upstream licenses. Preserve
copyright notices, source offers and license texts as required.

Before redistributing an image:
- Inventory every package and exact version.
- Record license identifiers and source URLs.
- Include required license texts and attribution.
- Provide corresponding source code where licenses require it.
- Review firmware redistribution terms separately.
- Do not assume that Buildroot availability grants permission to redistribute
  vendor firmware or proprietary assets.
- Review emulator core licenses individually. Cores with non-commercial or
  otherwise restrictive licenses are excluded from the default build.

The initial included cores are Gambatte and FCEUmm, both GPL-2.0+. RetroArch is
GPL-3.0+. The H700 device-tree and kernel patch provenance is documented in
DEVICE_TREE_PROVENANCE.md and KERNEL_PATCHES.md.

The repository's own license will be selected once the contribution and
distribution model is agreed. Do not infer a project-wide license from
individual files.
