# NEXUS OS

Modularna dystrybucja Linux dla Anbernic RG40XX H (Allwinner H700).

> **Status: wczesny szkielet projektu.** To repozytorium nie zawiera jeszcze kompletnego systemu ani obrazu startowego. Konfiguracja sprzętowa, bootloader, kernel, DTB i układ partycji wymagają audytu oraz testów na urządzeniu.

## Założenia
- Buildroot jako baza systemu.
- Modułowa architektura i mały rozmiar obrazu.
- Interfejs domyślnie po polsku.
- Obsługa emulatorów, RetroArch, EmulationStation i PortMaster (po weryfikacji zgodności).
- Aktualizacje, kopie zapasowe, diagnostyka i profile wydajności.
- Usługi sieciowe wyłączone domyślnie.
- Testy wyłącznie na osobnej karcie microSD; bez modyfikowania oryginalnego nośnika.

## Najważniejsza zasada
Nie łączymy przypadkowo komponentów z różnych stosów BSP/mainline. Kernel, DTB, bootloader i konfiguracja partycji muszą tworzyć jeden spójny zestaw dla RG40XX H.

## Dokumentacja
- [Architektura](docs/ARCHITECTURE.md)
- [Audyt sprzętu](docs/HARDWARE_AUDIT.md)
- [Łańcuch rozruchu](docs/BOOT_CHAIN.md)
- [Plan rozwoju](docs/ROADMAP.md)
- [Plan testów](docs/TEST_PLAN.md)
- [Licencje](docs/LICENSING.md)
- [Środowisko deweloperskie](docs/DEVELOPMENT_HOST.md)

## Status
Na tym etapie repozytorium zawiera dokumentację, strukturę Buildroot external tree, wstępną konfigurację i skrypty walidacyjne. Nie jest to jeszcze konfiguracja umożliwiająca uruchomienie urządzenia.

## Wkład
Zobacz [CONTRIBUTING.md](CONTRIBUTING.md).