# Gamepad H700 import audit

- Driver source: ROCKNIX/rocknix-joypad, commit
  ac1be0fa0c4e1f7feb9a900fc428d7ac6014029c.
- Driver tarball SHA-256:
  fe66820546d4477a01c52363c11d2bd471eb36d036b8cc652f7ab8e123d294c9.
- H700 build selection: DEVICE=H700, which selects the single-ADC module.
- Required kernel patch: adc-keys exports joypad_input_g and redirects keycode
  316 to BTN_MODE. This patch is included as a local, isolated Buildroot patch.
- Kernel config already enables CONFIG_KEYBOARD_ADC, CONFIG_IIO,
  CONFIG_SUN20I_GPADC, CONFIG_INPUT_JOYSTICK and CONFIG_PWM in the selected
  Linux 7.3.5 config.
- The package is deliberately not selected in the default image.

The module's build is not sufficient to prove correct GPIO wiring or stick
calibration. Validate the existing RG40XX H DTS and physical controls before
enabling the package by default.
