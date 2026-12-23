# NEXUS OS

Modularna dystrybucja Linux dla Anbernic RG40XX H (Allwinner H700).

> **Status: development.** Projekt ma już szkielet Buildroot, bazowy pakiet systemowy i automatyczny build początkowego root filesystem. Obecne artefakty CI są wyłącznie rootfs — nie są obrazem startowym i nie należy ich zapisywać na karcie urządzenia.

## Założenia
- Buildroot jako baza systemu.
- Docelowo mainline Linux, Panfrost i dopasowany U-Boot H700.
- Modułowa architektura i niewielki rozmiar obrazu.
- Interfejs domyślnie po polsku.
- EmulationStation, RetroArch, emulatory i PortMaster po weryfikacji zgodności.
- Aktualizacje, kopie zapasowe, diagnostyka i profile wydajności.
- Usługi sieciowe wyłączone domyślnie.
- Testy wyłącznie na osobnej karcie microSD, bez modyfikowania oryginalnego nośnika.

## Pierwszy rootfs
Wymagany Linux x86_64 lub Ubuntu VM z pakietami kompilacyjnymi:

    make validate
    make host-check
    make build-rootfs

Skrypt pobiera Buildroot 2026.11, konfiguruje external tree i kompiluje
rootfs. Domyślnie używa dwóch zadań równoległych i katalogu ~/nexus-work.
Można zmienić katalog przez NEXUS_WORKDIR i liczbę zadań przez JOBS.

Szczegóły: [konfiguracja VM](docs/VM_SETUP.md) i
[decyzja o stosie sprzętowym](docs/HARDWARE_STACK.md).

## Dokumentacja
- [Architektura](docs/ARCHITECTURE.md)
- [Audyt sprzętu](docs/HARDWARE_AUDIT.md)
- [Stos sprzętowy i decyzje](docs/HARDWARE_STACK.md)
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
