# NEXUS OS

Modularna dystrybucja Linux dla Anbernic RG40XX H (Allwinner H700).

> **Status: development.** Projekt zawiera szkielet Buildroot, pakiet bazowy, mainline kernel 7.3.5 i dwa warianty DTB panelu. Automatyczny build CI ma przygotować kernel i root filesystem. To nadal nie jest kompletny obraz startowy — brakuje dopasowanego U-Boot/TF-A, ostatecznego układu partycji i testów na urządzeniu.

## Założenia
- Buildroot jako baza systemu.
- Mainline Linux, Panfrost i dopasowany U-Boot H700.
- Modułowa architektura i niewielki rozmiar obrazu.
- Interfejs domyślnie po polsku.
- EmulationStation, RetroArch, emulatory i PortMaster po weryfikacji zgodności.
- Aktualizacje, kopie zapasowe, diagnostyka i profile wydajności.
- Usługi sieciowe wyłączone domyślnie.
- Testy wyłącznie na osobnej karcie microSD, bez modyfikowania oryginalnego nośnika.

## Budowanie
W Ubuntu x86_64:

    make validate
    make host-check
    make build-rootfs

Skrypt pobiera Buildroot 2026.11, konfiguruje kernel i rootfs oraz kompiluje
artefakty. Domyślnie używa dwóch zadań równoległych i katalogu ~/nexus-work.
Można zmienić katalog przez NEXUS_WORKDIR i liczbę zadań przez JOBS.

GitHub Actions wykonuje analogiczny build i publikuje artefakty CI po
zakończeniu kompilacji. Artefakty są wyłącznie kernelem, DTB i rootfs.
Nie są obrazem do flashowania.

Szczegóły: [konfiguracja VM](docs/VM_SETUP.md),
[decyzja o stosie sprzętowym](docs/HARDWARE_STACK.md) i
[pochodzenie device tree](docs/DEVICE_TREE_PROVENANCE.md).

## Dokumentacja
- [Architektura](docs/ARCHITECTURE.md)
- [Audyt sprzętu](docs/HARDWARE_AUDIT.md)
- [Stos sprzętowy i decyzje](docs/HARDWARE_STACK.md)
- [Pochodzenie DTB](docs/DEVICE_TREE_PROVENANCE.md)
- [Łańcuch rozruchu](docs/BOOT_CHAIN.md)
- [Plan rozwoju](docs/ROADMAP.md)
- [Plan testów](docs/TEST_PLAN.md)
- [Licencje](docs/LICENSING.md)
- [Środowisko deweloperskie](docs/DEVELOPMENT_HOST.md)

## Ważne
Nie łączymy przypadkowo komponentów z różnych stosów BSP/mainline. Kernel,
DTB, bootloader i konfiguracja partycji muszą tworzyć jeden spójny zestaw.
Nie publikujemy obrazu do flashowania, dopóki nie przejdzie kontroli
rozruchu, sprzętu, integralności i procedury odzyskiwania.

## Wkład
Zobacz [CONTRIBUTING.md](CONTRIBUTING.md).
