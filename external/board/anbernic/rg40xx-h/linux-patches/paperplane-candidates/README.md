# PaperPlaneOS H700 kernel patch candidates

This directory is a source archive for review only. It is deliberately outside
the active Buildroot kernel patch series; none of these files is applied by the
NEXUS build.

## Compatibility baseline

PaperPlaneOS's H700 recipe declares Linux 7.2.0. NEXUS OS currently targets
Linux 7.3.5. Every candidate therefore requires a 7.3.5 applicability check
and, where necessary, a reviewed port before activation.

## Imported source patches

The following original PaperPlaneOS files are stored in this directory:

- `2002-Update-sun8i_tcon_top.c.patch` — ROCKNIX TCON register change; display/panel behavior must be confirmed on RG40XX H.
- `2009-drm-panel-mipi-log-the-prepare-and-enable-times.patch` — diagnostic timing logs for the PaperPlane MIPI panel driver.
- `2010-asoc-sun4i-codec-the-speaker-wait-is-50-ms.patch` — speaker start delay tuned on RG SP; do not assume the same amplifier timing on RG40XX H.
- `2011-asoc-sun4i-codec-suspend-the-card-with-the-system.patch` — ASoC suspend/resume behavior; requires kernel review and device testing.

## Additional PaperPlane candidates not yet imported

These source files are identified in PaperPlaneOS `chips/h700/kernel/kernels.json`
and remain to be reviewed before import:

- `2012-mmc-sunxi-mmc-reset-a-controller-that-stopped-answering.patch`
- `2013-mmc-sunxi-mmc-stock-phases-at-50-mhz-high-speed.patch`
- `2017-drm-sun4i-rgb-set-the-panel-orientation-before-registration.patch`
- `2019-drm-bridge-dw-hdmi-drop-a-stale-force-on-detect.patch`
- `2020-asoc-sun4i-codec-speaker-amplifier-off-at-shutdown.patch`
- `2022-i2c-mv64xxx-mark-the-adapter-suspended-in-noirq-suspend.patch`
- `2023-mmc-sunxi-mmc-leave-a-power-sequence-to-the-card-scan.patch`
- `2025-input-gpio-keys-read-a-held-key-again-until-it-is-released.patch`
- `2026-input-gpio-keys-rocknix-joypad-the-d-pad-as-the-left-stick.patch`

Original source directory:
https://github.com/PaperPlaneOS/paperplane/tree/main/chips/h700/kernel/patches

## Hardware and integration cautions

Some patches were developed for RG SP or RG34XX rather than RG40XX H.
Patches that alter speaker GPIO timing, MMC signal phases, GPIO key polling,
D-pad routing, or I2C suspend behavior must not be enabled without confirming
the RG40XX H wiring, DTS nodes, and userspace expectations.

In particular, patch 2013 requires the PaperPlane-specific
`paperplane,hs-phase-180` Device Tree property. It must not be enabled unless
NEXUS deliberately adds and validates that property for the target board.

## Required workflow

1. Compare each candidate against the active NEXUS patch series.
2. Check it against the exact Linux 7.3.5 source used by NEXUS.
3. Port or refresh context where required and document semantic changes.
4. Run dry-run patch application, kernel compilation, and hardware tests.
5. Move a candidate into the active patch series only after review.

Do not copy candidates into the active `linux-patches` directory.
