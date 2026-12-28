# Upstream baseline import log: Batocera H700

Status: exact upstream baseline build; no NEXUS modifications are applied to the Batocera source tree.

## Purpose

Create a reproducible, known-upstream H700 build first. After the baseline image is produced and recorded, NEXUS-specific changes will be layered separately and documented as NEXUS changes. This baseline is **Batocera**, not yet a NEXUS-branded image.

## Pinned upstream sources

- Project: https://github.com/batocera-linux/batocera.linux
- Upstream branch observed: `master`
- Exact Batocera commit: `0692a5b1d1e8db1fb5f1f759e9a295c75ada0732`
- Buildroot submodule repository: https://github.com/batocera-linux/buildroot
- Exact Buildroot submodule commit: `0d39a85ad0e49bc6104ac57b62bca53b6ce915d2`
- Target board configuration: `configs/batocera-h700.board`
- Board configuration blob SHA: `d02e288356836be5f77618594ae43f895d372c44`
- H700 kernel configuration: `board/batocera/allwinner/h700/linux-sun50i-h700.config`
- Kernel configuration blob SHA: `8b35c628152dcab09795eabf9fadb886a3a0b34c`
- H700 Linux patch directory: `board/batocera/allwinner/h700/linux_patches/`
- Patch directory tree SHA: `7d0c3079db9c6674433dfb79f8371b2f3fea90b7`
- H700 DTS directory: `board/batocera/allwinner/h700/dts/`
- DTS directory tree SHA: `07ecd0891d55dfc9114d26fe137bc702eee0c94d`
- RG40XX H DTS: `board/batocera/allwinner/h700/dts/allwinner/sun50i-h700-anbernic-rg40xx-h.dts`
- RG40XX H DTS blob SHA: `a34b784ac37f2c1d37540d114740d6cf52d53fbd`

## What is taken 1:1

The baseline workflow checks out the exact Batocera commit above, including its pinned Buildroot submodule, and runs the upstream target `make h700-build`. It does not substitute NEXUS kernel patches, NEXUS kernel configuration, NEXUS boot scripts, or NEXUS rootfs packages into this baseline build.

The upstream H700 board configuration selects Linux kernel **7.4.0**, the Batocera H700 kernel configuration and patch directory, the H700 DTS set, and the Anbernic H700 bootloader package. The RG40XX H and its V2 panel DTS are part of the upstream DTS set.

## Build record

The GitHub Actions workflow is `.github/workflows/build-batocera-h700-baseline.yml`. First baseline run: https://github.com/solaris156/nexus-os/actions/runs/52282658910 (run ID 52282658910; started 2026-12-28). Status at log update: in progress. Artifact name on success: `batocera-h700-upstream-1to1-baseline`. Image SHA256 and final result will be added after completion.

## Separation of upstream and NEXUS work

- `UPSTREAM 1:1`: source files and build logic from the pinned Batocera commit; do not edit them in place.
- `NEXUS DELTA`: any later NEXUS-specific changes, recorded separately with file path, reason, and commit.
- Do not claim that a Batocera baseline artifact is a NEXUS image.
- Do not flash an image until its board/panel/DRAM compatibility is confirmed.

## Licensing

Batocera and its bundled components retain their original licenses and notices. This log records provenance; it does not replace upstream license files or attribution.
