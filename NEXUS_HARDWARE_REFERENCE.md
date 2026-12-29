# NEXUS OS — RG40XX H Hardware Reference

Status: working reference, based on the StockMod audit supplied for this project. This document separates observed values from integration assumptions. It is not a claim that the hardware path has already been validated on Linux 7.3.5.

## 1. Target platform

- Device: Anbernic RG40XX H
- SoC family: Allwinner H700
- Reference system audited: StockMod
- Reference kernel: Linux 4.9.170, ARM64
- NEXUS OS kernel configuration currently targets Linux 7.3.5.

## 2. LCD panel — observed in StockMod audit

Identified panel string: `fog_fj035fhd05_v1`.

| Parameter | Observed value |
|---|---:|
| Resolution | 640 × 480 |
| Pixel clock | 24 MHz |
| Horizontal total | 770 |
| Horizontal back porch | 46 |
| Horizontal sync width | 20 |
| Vertical total | 522 |
| Vertical back porch | 15 |
| Vertical sync width | 4 |
| Approximate refresh | 59.71 Hz |

The audit also reported `lcd_pwm_used=1`, `lcd_pwm_ch=0`, `lcd_pwm_freq=50000`, `lcd_pwm_pol=1`, and `lcd_backlight=50`.

## 3. Backlight and PWM — observed in StockMod audit

- PWM controller platform: `300a000.pwm`.
- Six PWM channels were reported.
- PWM0 was enabled with a 20,000 ns period and 5,547 ns duty cycle (about 27.735%).
- PWM0 was mapped to PD28; pinmux output identified PD28 as `pwm0`.
- LCD signals were reported on PD0–PD27 with function `lcd0`.
- PWM1 and PWM2 were inactive.
- PWM3 was requested with a 500,000 ns period and zero duty cycle; it was inactive.
- PWM4 and PWM5 were inactive.
- The audit did not find `/sys/class/backlight` in the inspected StockMod environment.

Do not assume the firmware's `lcd_backlight=50` value is equivalent to the observed PWM duty cycle.

## 4. Framebuffer observation

The inspected framebuffer reported:

- 640 × 480
- 16 bits per pixel
- line length: 2,560 bytes
- `smem_start=0xFF800000`
- `smem_len=7,372,800` bytes

The memory region size is numerically equal to six 2,560 × 480 buffers. This alone does not prove that six framebuffers were active.

## 5. Kernel and graphics integration cautions

The StockMod reference uses Linux 4.9.170. NEXUS OS targets Linux 7.3.5. Do not copy the legacy kernel configuration, panel driver, PWM wiring, or binary graphics libraries into NEXUS OS without checking the corresponding 7.3.5 driver interfaces, Device Tree bindings, clocks, pinctrl, regulators, and ABI.

Before enabling a `pwm-backlight` Device Tree node, verify:
1. the panel's actual power and backlight wiring;
2. the PWM controller and channel mapping in the NEXUS kernel;
3. pinctrl ownership of PD28;
4. polarity and duty-cycle behavior on the physical device;
5. whether an upstream or existing H700 driver already exposes a backlight device.

The audit identified the string `allen_get_lcd_type` and panel initialization string `lcd_panel_fog_fj035fhd05_v1_init`. Their presence does not, by itself, document the complete panel-detection sequence.

## 6. StockMod emulator inventory — reference only

The supplied audit reported a RetroArch cores directory of approximately 658 MB and listed cores including:

- NES: FCEUmm, Nestopia, Mesen
- SNES: Snes9x variants
- GB/GBC: Gambatte, SameBoy, Gearboy
- GBA: mGBA, gpSP, VBA variants
- Mega Drive: Genesis Plus GX, PicoDrive
- PS1: PCSX-ReARMed variants, SwanStation
- N64: Mupen64Plus Next, Parallel N64
- Dreamcast: Flycast
- Arcade: FBNeo and MAME variants
- Nintendo DS: melonDS
- DOS: DOSBox Pure
- ScummVM and additional Atari, Commodore, PC Engine, Neo Geo and Jaguar-related cores

This is an inventory of files found in the reference environment, not a compatibility or redistribution approval. Each core must be checked for H700 performance, dependencies, license, source provenance, and build reproducibility before inclusion in NEXUS OS.

The audit also found PPSSPP and Flycast configuration files and graphics libraries such as `libmali`, `libEGL`, and `libGLES`. Do not copy those binaries into NEXUS OS without ABI and driver-stack validation. NEXUS OS currently plans a Mesa/Panfrost/DRM/KMS/SDL-based graphics path, which differs from the StockMod stack.

## 7. Verification checklist for NEXUS OS

- [ ] Confirm the exact panel and timing on the physical RG40XX H.
- [ ] Compare panel timing with the Linux 7.3.5 H700 Device Tree and driver.
- [ ] Verify PWM0 / PD28 pinmux and polarity.
- [ ] Implement and test a backlight interface only after wiring and DT validation.
- [ ] Verify framebuffer/DRM mode and refresh rate.
- [ ] Test suspend/resume and screen reinitialization.
- [ ] Benchmark each proposed emulator/core on the actual device.
- [ ] Review license and redistribution terms for every bundled component.

## 8. Evidence and limitations

This reference is derived from the StockMod audit text and emulator inventory supplied in the project conversation. It does not claim that the original audit archives were independently re-opened in full, nor that any of the listed components have been ported or tested on NEXUS OS.

Values marked as observed describe the inspected StockMod environment. Compatibility with NEXUS OS remains to be established through source review, builds, and physical-device tests.
