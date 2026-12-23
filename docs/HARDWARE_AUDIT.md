# Hardware audit checklist

No device-specific configuration is final until each item is verified on the
actual RG40XX H hardware revision.

| Area | Evidence required | Status |
|---|---|---|
| SoC | Device tree, kernel logs, stock firmware | Pending |
| CPU/RAM | /proc/cpuinfo, /proc/meminfo | Pending |
| GPU | Kernel driver, userspace renderer, test output | Pending |
| Display | Panel ID, timings, rotation, brightness control | Pending |
| Controls | Input device mapping and event codes | Pending |
| Audio | Codec, mixer paths, speaker/headphone tests | Pending |
| Wi-Fi | Chipset, driver, firmware, regulatory behavior | Pending |
| Bluetooth | Controller, firmware, pairing/audio tests | Pending |
| Battery | Gauge/charger driver, capacity and charging data | Pending |
| Suspend | Suspend/resume, wake sources, battery drain | Pending |
| Storage | SD controller, card compatibility, partition map | Pending |
| Thermal | Temperature sensors and throttling behavior | Pending |

Prefer read-only inspection of stock firmware and logs. Preserve original
microSD contents. Record commands, outputs, firmware version and board revision.
