#!/usr/bin/env python3
"""Static regression checks for the launcher battery indicator."""

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
source = (ROOT / "external/package/nexus-launcher/src/main.cpp").read_text(encoding="utf-8")
kernel = (ROOT / "external/board/anbernic/rg40xx-h/linux-defconfig-fragment.config").read_text(encoding="utf-8")
docs = (ROOT / "docs/LAUNCHER.md").read_text(encoding="utf-8")

checks = {
    "odczyt interfejsu power_supply": "/sys/class/power_supply" in source,
    "wykrywanie baterii": 'trim(type) != "Battery"' in source,
    "odczyt procentowego poziomu": ' / "capacity"' in source and '"%"' in source,
    "status ładowania": 'status) == "Charging"' in source,
    "odświeżanie co około minutę": "now - lastBatteryCheck >= 60000" in source,
    "obsługa braku danych": '"Bateria: --"' in source,
    "obsługa power supply w jądrze": "CONFIG_POWER_SUPPLY=y" in kernel,
    "dokumentacja wskaźnika": "poziom naładowania baterii w procentach" in docs,
}
failed = [name for name, ok in checks.items() if not ok]
if failed:
    raise SystemExit("Test wskaźnika baterii nie powiódł się: " + ", ".join(failed))
print("Wskaźnik baterii: wszystkie kontrole statyczne zakończone powodzeniem.")
