# NEXUS OS

Modularna dystrybucja Linux dla Anbernic RG40XX H (Allwinner H700).

> **Status: eksperymentalny build.** Repozytorium zawiera Buildroot 2026.11,
> mainline Linux 7.3.5, dwa warianty DTB panelu oraz pakiet U-Boot/TF-A
> budujący osobne warianty LPDDR3 i LPDDR4. CI przygotowuje dwa kandydackie
> obrazy microSD. Nie zostały jeszcze uruchomione i zweryfikowane na fizycznym
> RG40XX H. Nie traktuj ich jako gotowego wydania.

## Założenia
- Buildroot jako baza systemu.
- Mainline Linux, Panfrost i dopasowany U-Boot H700.
- Modułowa architektura i niewielki rozmiar obrazu.
- Interfejs docelowo po polsku.
- EmulationStation, RetroArch, emulatory i PortMaster po weryfikacji zgodności.
- Aktualizacje, kopie zapasowe, diagnostyka i profile wydajności.
- Usługi sieciowe wyłączone domyślnie.
- Testy wyłącznie na osobnej karcie microSD, bez modyfikowania oryginalnego nośnika.

## Budowanie
W Ubuntu x86_64:

    make validate
    make host-check
    make build-rootfs

Skrypt pobiera Buildroot 2026.11, kompiluje kernel, rootfs i dwa warianty
U-Boot, a następnie składa kandydackie obrazy microSD:
- nexus-os-rg40xx-h-lpddr3.img
- nexus-os-rg40xx-h-lpddr4.img

Domyślnie używa dwóch zadań równoległych i katalogu ~/nexus-work.
Można zmienić katalog przez NEXUS_WORKDIR i liczbę zadań przez JOBS.

## Ważne przed testem
Trzeba ustalić, czy konkretna konsola ma LPDDR3 czy LPDDR4 oraz który panel
LCD jest zamontowany. W pliku nexus-boot.conf wybierany jest wariant panelu:
rg40xx-h albo rg40xx-h-v2-panel. Nie wybieraj obrazu DRAM na chybił trafił.
Nie publikujemy obrazu jako wydania stabilnego przed testem rozruchu,
sterowania, dźwięku, Wi-Fi, Bluetooth, baterii i uśpienia.

## Dokumentacja
- [Architektura](docs/ARCHITECTURE.md)
- [Audyt sprzętu](docs/HARDWARE_AUDIT.md)
- [Stos sprzętowy i decyzje](docs/HARDWARE_STACK.md)
- [Pochodzenie DTB](docs/DEVICE_TREE_PROVENANCE.md)
- [Łańcuch rozruchu](docs/BOOT_CHAIN.md)
- [Konfiguracja VM](docs/VM_SETUP.md)
- [Plan rozwoju](docs/ROADMAP.md)
- [Plan testów](docs/TEST_PLAN.md)
- [Licencje](docs/LICENSING.md)

## Wkład
Zobacz [CONTRIBUTING.md](CONTRIBUTING.md).
