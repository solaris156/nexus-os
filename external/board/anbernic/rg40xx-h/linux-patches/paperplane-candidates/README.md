# PaperPlaneOS H700 kernel patch candidates

This directory preserves original PaperPlaneOS patch files for NEXUS review.
It is intentionally outside the active Buildroot patch directory: Buildroot
does not apply anything in this folder.

## Kernel baseline

- PaperPlaneOS H700 recipe: Linux 7.2.0.
- NEXUS OS: Linux 7.3.5.
- Source: https://github.com/PaperPlaneOS/paperplane/tree/main/chips/h700/kernel/patches
- PaperPlane source commit previously inspected: `0ea4e485c7ed91df84a8af4f9077f150ef0f0199`.
- NEXUS target: Anbernic RG40XX H, Allwinner H700.

## Imported source patches and assessment

| Patch | NEXUS assessment |
|---|---|
| 2002 TCON port select | Hardware/display-specific one-register change. Keep for comparison only; verify panel first-row issue on RG40XX H. |
| 2009 MIPI panel timing logs | Added to the active trial series as patch 053. Diagnostic-only; compile check pending. |
| 2010 speaker wait 50 ms | Tuned on RG SP. Do not apply without checking RG40XX H amplifier startup/pop behavior. |
| 2011 ASoC suspend | Potential overlap with the existing NEXUS/Batocera codec suspend patch 027. Do not stack without a semantic diff. |
| 2012 sunxi MMC controller recovery | Substantial driver change (watchdog, reset and recovery paths). Keep isolated until reviewed and stress-tested with both SD slots. |
| 2013 MMC 180-degree phases | Not applicable as-is: requires `paperplane,hs-phase-180`, which NEXUS does not set. Do not enable. |
| 2017 RGB panel orientation | Added to the active trial series as patch 054. The connector helper and insertion point exist in current mainline; Linux 7.3.5 compile check pending. |
| 2019 DW-HDMI force state | PaperPlane's described failure depends on a forced HDMI boot state. NEXUS boot arguments do not currently set `video=HDMI-A-1:d`; no demonstrated need yet. |
| 2020 speaker shutdown | Depends on the RG SP codec GPIO and ASoC card setup; review against NEXUS patch 027 before considering. |
| 2022 mv64xxx I2C suspend | Not an H700 controller path; no evidence that RG40XX H uses this Marvell controller. Not a target-board candidate. |
| 2023 sunxi MMC power-sequence scan | Added to the active trial series as patch 055. The RG40XX H inherits the RG35XX Plus SDIO Wi-Fi `mmc-pwrseq` node; compile and boot-time Wi-Fi checks pending. |
| 2025 GPIO held-key polling | Adds a PaperPlane-specific DT property and modifies generic gpio-keys behavior. No target-board symptom established. |
| 2026 shared D-pad routing | Depends on PaperPlane's `pp_dpad` infrastructure, which NEXUS does not carry. Not drop-in compatible. |

## Already present in NEXUS

The PaperPlane 2018 single-ADC joystick driver and 2021 calibration patch
already correspond to NEXUS upstream entries 011 and 012. Do not duplicate them.
The NEXUS RG40XX H DTS already has its own joypad configuration and HDMI
audio node enables. Preserve those instead of copying PaperPlane's board DTS.

## Integration rules

1. Never activate a candidate solely because it targets H700.
2. Check exact applicability against the NEXUS Linux 7.3.5 source tree.
3. Review interactions with the existing 52-patch Batocera/ROCKNIX series and
   the local DE33 patch.
4. For DTS changes, verify the actual RG40XX H wiring and board revision.
5. Run patch dry-runs, kernel build, and physical-device tests before treating
   a trial patch as validated.

Patches 053, 054 and 055 are enabled experimentally in this test branch only.
They are not hardware-validated. All other candidates remain archive-only.
