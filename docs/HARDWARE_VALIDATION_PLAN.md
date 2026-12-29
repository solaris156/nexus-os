# RG40XX H Hardware Validation Plan

## Target

Anbernic RG40XX H, Allwinner H700. The current NEXUS Buildroot configuration targets AArch64/Cortex-A53 and Linux 7.3.5. All hardware changes require validation on the physical device.

## Display reference from StockMod audit

The supplied StockMod audit identifies panel string `fog_fj035fhd05_v1` and reports:

- Active resolution: 640x480
- Pixel clock: 24 MHz
- Horizontal total/back porch/sync: 770 / 46 / 20
- Vertical total/back porch/sync: 522 / 15 / 4
- Reported refresh: approximately 59.71 Hz
- PWM channel: 0; reported frequency 50 kHz
- PWM0 platform: `300a000.pwm`, mapped to PD28
- Observed PWM period: 20,000 ns; duty: 5,547 ns (about 27.7%)

These are observations from the StockMod Linux 4.9.170 environment, not a ready-made Linux 7.3.5 device-tree configuration.

## Required validation

1. Compare the panel timings with the NEXUS DTS and active DRM panel driver.
2. Confirm panel initialization and stable boot across cold and warm starts.
3. Verify backlight polarity, PWM period, duty range, and user-facing brightness control.
4. Confirm controls and GPIO assignments do not conflict with display/PWM pins.
5. Validate audio, headphone detection, battery gauge, charging, Wi-Fi, Bluetooth, suspend and resume.
6. Capture kernel logs and relevant sysfs/debugfs state for each test.

## Important cautions

- Do not copy the StockMod 4.9.170 kernel configuration or vendor driver wholesale into Linux 7.3.5.
- Do not add a `pwm-backlight` node until the active PWM controller, pinmux, polarity, and panel wiring are verified against the NEXUS kernel.
- The reported framebuffer memory region is not proof of six active framebuffers.
- Vendor Mali/EGL/GLES binaries must not be copied without ABI, licensing, and driver-stack validation.

## Test record

Record device revision, NEXUS commit, kernel version, DTS, boot log, panel identifier, measured refresh, brightness range, suspend/resume result, and regressions.
