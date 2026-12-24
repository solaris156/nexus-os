#!/usr/bin/env python3
"""Check that the NEXUS default image keeps its Polish locale and UI strings."""

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def read(path):
    return (ROOT / path).read_text(encoding="utf-8")

def require(condition, message):
    if not condition:
        raise SystemExit(f"Test lokalizacji nie powiódł się: {message}")

def main():
    config = read("external/configs/nexus_rg40xx_h_defconfig")
    locale = read("external/package/nexus-base/nexus-locale.sh")
    launcher = read("external/package/nexus-launcher/src/main.cpp")
    app_manager = read("external/package/nexus-app-manager/src/main.cpp")
    systems = read("external/package/nexus-launcher/src/systems.conf")
    docs = read("docs/LOCALIZATION.md")
    retroarch = read("external/package/nexus-retroarch/retroarch.cfg")

    require("BR2_ENABLE_LOCALE=y" in config, "włącz obsługę lokalizacji w Buildroot")
    require('BR2_GENERATE_LOCALE="pl_PL.UTF-8"' in config, "generuj lokalizację pl_PL.UTF-8")
    require("BR2_PACKAGE_DEJAVU=y" in config, "dołącz czcionkę obsługującą polskie znaki")
    require("export LANG=pl_PL.UTF-8" in locale, "ustaw domyślny język")
    require("export LANGUAGE=pl_PL:pl" in locale, "ustaw język komunikatów")
    require("export LC_ALL=pl_PL.UTF-8" in read("external/package/nexus-launcher/S99nexus-launcher"),
            "przekaż lokalizację do menu uruchamianego przez init")
    for glyph in "ąćęłńóśźżĄĆĘŁŃÓŚŹŻ":
        require(glyph in launcher or glyph in app_manager or glyph in docs,
                f"brak polskich znaków UTF-8: {glyph}")
    for phrase in ("Witaj w NEXUS OS", "Wyłączyć konsolę?", "Wybierz platformę"):
        require(phrase in launcher, f"brak polskiego tekstu w menu: {phrase}")
    for phrase in ("MENEDŻER APLIKACJI", "Brak dostępnych pakietów", "Odświeżanie katalogów"):
        require(phrase in app_manager, f"brak polskiego tekstu w menedżerze: {phrase}")
    require("Przenośna konsola PlayStation" in systems, "brak polskiej nazwy platformy PSP")
    require("pl_PL.UTF-8" in docs, "brak dokumentacji lokalizacji")
    require('user_language = "14"' in retroarch, "RetroArch nie jest ustawiony na język polski")

    print("Lokalizacja polska: konfiguracja i podstawowe teksty interfejsu są obecne.")

if __name__ == "__main__":
    main()
