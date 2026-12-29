# NEXUS OS — RG40XX H Hardware Reference

## Scope and confidence

This document records hardware observations supplied from a StockMod audit and the current NEXUS configuration. StockMod observations describe a Linux 4.9.170 vendor environment. NEXUS currently targets Linux 7.3.5. Values must be revalidated on NEXUS before being treated as implementation settings.

## Platform

- Device: Anbernic RG40XX H
- SoC: Allwinner H700
- Architecture configured by NEXUS: AArch64, Cortex-A53
- NEXUS kernel version configured in Buildroot: 7.3.5
- StockMod kernel reported by the audit: 4.9.170

## LCD observations from StockMod

- Panel identifier: `fog_fj035fhd05_v1`
- Resolution: 640x480
- Pixel clock: 24 MHz
- Horizontal timing: total 770, back porch 46, sync width 20
- Vertical timing: total 522, back porch 15, sync width 4
- Reported refresh: approximately 59.71 Hz
- PWM reported channel: 0, nominal frequency 50 kHz
- PWM controller: `300a000.pwm`
- PWM0 mapped to PD28
- Observed PWM period: 20,000 ns
- Observed duty: 5,547 ns (approximately 27.7%)
- LCD pins PD0–PD27 were reported as `lcd0` in the audit.

The audit did not find `/sys/class/backlight` in the inspected StockMod environment. This does not prove that the NEXUS implementation should omit a backlight device.

## Framebuffer observation

The audit reported 640x480, 16 bpp, line length 2560, and a memory region of 7,372,800 bytes. The region size alone must not be interpreted as proof of six active framebuffers.

## Software observations

The StockMod audit found RetroArch core files for multiple platforms, including FCEUmm, Nestopia, Mesen, Snes9x variants, Gambatte, SameBoy, mGBA, Genesis Plus GX, PicoDrive, PCSX-ReARMed, SwanStation, Mupen64Plus Next, Parallel N64, Flycast, FBNeo, MAME variants, melonDS, DOSBox Pure, and ScummVM.

Presence in StockMod is reference evidence only. It does not confirm NEXUS compatibility, performance on RG40XX H, licensing for redistribution, or suitability for inclusion in the default image.

## NEXUS integration cautions

- Compare panel timing and pinmux with the Linux 7.3.5 DTS and active DRM driver.
- Do not port the 4.9.170 vendor configuration wholesale.
- Validate PWM polarity, period, duty range, and PD28 pinmux before adding or changing backlight support.
- Do not copy vendor Mali/EGL/GLES binaries without ABI and license review.
- Keep BIOS and ROM content user-supplied.

## Verification still required

1. Confirm exact board revision and panel identity on the target unit.
2. Confirm NEXUS DTS selection and panel initialization.
3. Test brightness control across the full usable range.
4. Verify audio, battery/charging, Wi-Fi, Bluetooth, suspend/resume, and secondary SD.
5. Record reproducible test logs against a specific NEXUS commit.

## Source note

The numerical LCD/PWM observations and software inventory above are transcribed from the user-provided StockMod audit outputs discussed in this project. The NEXUS kernel target and Buildroot package selections are taken from the repository's `nexus_rg40xx_h_defconfig` on `test/paperplane-rg40xxh-integration`.
