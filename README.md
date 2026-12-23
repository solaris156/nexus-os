# NEXUS OS

Modularna dystrybucja Linux dla Anbernic RG40XX H (Allwinner H700).

> **Status: eksperymentalny build.** Repozytorium zawiera Buildroot 2026.11,
> mainline Linux 7.3.5 z przypiętym zestawem poprawek H700, Mesa/Panfrost,
> SDL2/KMSDRM, Wi-Fi/Bluetooth, ALSA, prosty launcher SDL2, RetroArch oraz
> pakiet U-Boot/TF-A z osobnymi wariantami LPDDR3 i LPDDR4. Kandydackie obrazy
> microSD nie zostały jeszcze uruchomione i zweryfikowane na fizycznym RG40XX H.

## Co już jest w projekcie
- Buildroot i konfiguracja AArch64 Cortex-A53.
- Mainline kernel 7.3.5, H700 patch series i dwa warianty DTB panelu.
- Panfrost/Mesa oraz SDL2 KMSDRM/OpenGL ES.
- RTL8821CS Wi-Fi/Bluetooth: sterowniki, firmware, wpa_supplicant, BlueZ.
- ALSA i narzędzia diagnostyczne dźwięku.
- U-Boot v2026.04 + TF-A, osobne obrazy LPDDR3 i LPDDR4.
- Systemowy rootfs, partycja danych NEXUSDATA i diagnostyka.
- Launcher SDL2 z obsługą kontrolera, listą systemów i uruchamianiem RetroArch.
- RetroArch skonfigurowany pod KMS/DRM, OpenGL ES i ALSA.

## Budowanie
W Ubuntu x86_64:

    make validate
    make host-check
    make build-rootfs

Skrypt pobiera Buildroot 2026.11, kompiluje kernel, rootfs, U-Boot i składa:
- nexus-os-rg40xx-h-lpddr3.img
- nexus-os-rg40xx-h-lpddr4.img

Domyślnie używa dwóch zadań równoległych i katalogu ~/nexus-work.
Można zmienić katalog przez NEXUS_WORKDIR i liczbę zadań przez JOBS.

## Co jeszcze nie jest gotowe
RetroArch jest dodany, ale rdzenie libretro nie są jeszcze dołączone.
Launcher pokazuje systemy, lecz uruchomienie gry wymaga odpowiedniego pliku
rdzenia. Do wykonania pozostaje też test sprzętowy: panel, sterowanie, dźwięk,
Wi-Fi, Bluetooth, bateria, uśpienie i stabilność.

## Ważne przed testem
Trzeba ustalić, czy konkretna konsola ma LPDDR3 czy LPDDR4 oraz który panel
LCD jest zamontowany. Nie wybieraj obrazu DRAM na chybił trafił. W pliku
nexus-boot.conf wybierany jest wariant panelu: rg40xx-h albo
rg40xx-h-v2-panel. Kandydackie obrazy wymagają testów sprzętowych.

## Dokumentacja
- [Architektura](docs/ARCHITECTURE.md)
- [Audyt sprzętu](docs/HARDWARE_AUDIT.md)
- [Stos sprzętowy](docs/HARDWARE_STACK.md)
- [Pochodzenie DTB](docs/DEVICE_TREE_PROVENANCE.md)
- [Kernel patches](docs/KERNEL_PATCHES.md)
- [Launcher](docs/LAUNCHER.md)
- [Sieć i audio](docs/NETWORK_AUDIO.md)
- [Łańcuch rozruchu](docs/BOOT_CHAIN.md)
- [Konfiguracja VM](docs/VM_SETUP.md)
- [Plan rozwoju](docs/ROADMAP.md)
- [Plan testów](docs/TEST_PLAN.md)
- [Licencje](docs/LICENSING.md)

## Wkład
Zobacz [CONTRIBUTING.md](CONTRIBUTING.md).
