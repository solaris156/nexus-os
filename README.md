# NEXUS OS

Modularna dystrybucja Linux dla Anbernic RG40XX H (Allwinner H700). Domyślnym językiem systemu jest polski (`pl_PL.UTF-8`), z obsługą polskich znaków w interfejsie NEXUS.

> **Status: eksperymentalny build.** Repozytorium zawiera Buildroot 2026.11,
> mainline Linux 7.3.5 z przypiętym zestawem poprawek H700, Mesa/Panfrost,
> SDL2/KMSDRM, Wi-Fi/Bluetooth, ALSA, launcher SDL2, RetroArch i dwa warianty
> U-Boot/TF-A (LPDDR3/LPDDR4). Kandydackie obrazy microSD nie zostały jeszcze
> uruchomione i zweryfikowane na fizycznym RG40XX H.

## Język systemu

NEXUS OS używa polskiego jako domyślnego języka. Ustawienia `pl_PL.UTF-8` są generowane w konfiguracji Buildroot, a profil `/etc/profile.d/nexus-locale.sh` ustawia polskie komunikaty i formaty regionalne. Menu główne, menedżer aplikacji, narzędzia sieciowe i diagnostyczne NEXUS oraz podstawowa dokumentacja są przygotowywane po polsku. Nazwy własne projektów i polecenia techniczne pozostają niezmienione. Interfejsy programów zewnętrznych, takich jak PortMaster i emulatory, zależą od tłumaczeń dostarczanych przez ich autorów.

## Co już jest w projekcie
- Buildroot i konfiguracja AArch64 Cortex-A53.
- NEXUS App Manager 0.1.1: CLI do repozytoriów HTTPS, wyszukiwania, weryfikacji SHA-256 i instalacji paczek `.nexus` na `/userdata/apps`.
- Mainline kernel 7.3.5, H700 patch series i dwa warianty DTB panelu.
- Panfrost/Mesa oraz SDL2 KMSDRM/OpenGL ES.
- RTL8821CS Wi-Fi i Bluetooth H5 przez UART5: firmware, BlueZ, PipeWire i WirePlumber.
- ALSA/PipeWire oraz narzędzia diagnostyczne dźwięku.
- U-Boot v2026.01 + TF-A: jeden SPL rozpoznaje LPDDR3/LPDDR4 i rewizję panelu PE6.
- Systemowy rootfs, partycja danych NEXUSDATA i diagnostyka.
- Launcher SDL2 z obsługą kontrolera, drugiej karty microSD, aliasów ROM, wznowienia ostatniej gry i menu przełączania RetroArch.
- Bezpieczny montaż drugiej karty SD tylko do odczytu oraz odwracalne profile CPU/GPU podczas gry.
- RetroArch dla KMS/DRM, OpenGL ES i ALSA.
- Rdzenie libretro Gambatte (Game Boy), mGBA (Game Boy Advance) i FCEUmm (NES).
- PPSSPP 2.0.2 jako osobny emulator PSP, z SDL3/SDL3_ttf i renderowaniem EGL/OpenGL ES; Vulkan wyłączony dla H700.

## Katalog zewnętrznych źródeł

Projekt ma centralny katalog kandydackich źródeł w `configs/repositories.json` oraz zasady integracji w [docs/REPOSITORIES.md](docs/REPOSITORIES.md). NEXUS App Manager 0.1.1 ma backend CLI i interfejs SDL2. Pełny oficjalny PortMaster GUI + HarbourMaster jest osobnym pakietem Buildroot i ma własny kafelek w launcherze. Obsługuje indeksy HTTPS w formacie NEXUS, wyszukiwanie, weryfikację SHA-256 i instalowanie paczek `.nexus` na partycji danych. Instrukcja znajduje się w [docs/APP_MANAGER.md](docs/APP_MANAGER.md).

Uwzględnione grupy:
- firmware i projekty H700: StockOS Modification, muOS, KNULLI, ROCKNIX, Batocera i MinUI;
- gry i porty: PortMaster oraz PortMaster Runtimes jako dwa osobne komponenty;
- emulatory: RetroArch, Libretro Cores, Libretro Buildbot, PPSSPP, Flycast, MAME, DOSBox Staging oraz referencyjnie Dolphin, DuckStation i PCSX2;
- grafika i multimedia: Linux, Mesa, freedesktop.org, SDL i zasoby interfejsu;
- aplikacje i narzędzia: OpenSSH, Syncthing, rclone, yt-dlp (t-dl) i File Browser mają opcjonalne receptury Buildroot; aria2 ma wstępną recepturę na gałęzi roboczej, której suma źródła i kompilacja wymagają potwierdzenia;
- hosting kodu: GitHub, GitLab, Codeberg i SourceForge; dodatkowo RetroPie Setup, scrcpy (narzędzie hosta), Xfce (opcjonalny desktop) i nierozpoznane jeszcze Universal ROM Tools.

Źródła zewnętrzne są katalogowane, ale nie są automatycznie uznawane za bezpieczne lub zgodne. scrcpy jest narzędziem dla komputera obsługującego Androida, a nie dla samej konsoli; Xfce pozostaje opcjonalnym wariantem ze względu na ograniczone zasoby H700. Universal ROM Tools jest zapisany jako nierozpoznane źródło bez linku, dopóki nie zostanie potwierdzony oficjalny projekt. Tiny Scraper jest osobnym kandydatem do adaptacji na RG40XX H. Każdy pakiet wymaga sprawdzenia architektury, ABI, zależności, licencji i pochodzenia. Binaria innych dystrybucji nie są instalowane bezpośrednio do bazowego rootfs NEXUS OS.

## Budowanie

Środowiskiem deweloperskim jest Debian 13 AMD64 (np. minimalna instalacja w UTM). Ubuntu nie jest wymagane.

    make validate
    make host-check
    make build-rootfs

Skrypt pobiera Buildroot 2026.11, kompiluje kernel, rootfs, uniwersalny U-Boot i składa jeden obraz:
- nexus-os-rg40xx-h-universal-ab.img (p1 BOOT, p2 SYSTEM-A, p3 USERDATA, p4 SYSTEM-B)

Aktualizację nieaktywnego slotu systemowego (kernel, DTB i rootfs) przygotowuje polecenie `nexus-update install <plik-lub-https-url> <sha256>`. Nie aktualizuje ono U-Boot ani partycji BOOT.

Domyślnie używa dwóch zadań równoległych i katalogu `~/nexus-work`.
Można zmienić katalog przez `NEXUS_WORKDIR` i liczbę zadań przez `JOBS`.

## Integracja z innymi systemami

Najważniejsze rozwiązania z PaperPlane, ROCKNIX, Batocera, KNULLI i muOS oraz status ich przenoszenia opisuje [docs/UPSTREAM_INTEGRATION.md](docs/UPSTREAM_INTEGRATION.md). Dokument rozdziela funkcje już wdrożone od tych, które wymagają portu U-Boot, zmian frontendu lub testów na fizycznym urządzeniu.

## NEXUS App Manager

Po uruchomieniu systemu:

    nexus-apps repo list
    nexus-apps repo refresh
    nexus-apps search nazwa
    nexus-apps install package-id
    nexus-apps list
    nexus-apps run package-id
    nexus-apps remove-app package-id

Oficjalny indeks jest na razie pusty. Można dodawać własne indeksy HTTPS w formacie NEXUS. Pakiety można przygotowywać narzędziem `scripts/make-nexus-package.py`. Interfejs graficzny jest pierwszą wersją: pozwala przeglądać i instalować pakiety oraz odświeżać indeksy. Pełny PortMaster jest pobierany z oficjalnego wydania 2026.12.16-1557, sprawdzany SHA-256 i kopiowany przy pierwszym uruchomieniu do `/userdata/system/PortMaster`. Porty są przechowywane w `/userdata/roms/ports`; runtime'y pobiera się według potrzeb. Szczegóły: [docs/APP_MANAGER.md](docs/APP_MANAGER.md).

## Co jeszcze nie jest gotowe

Dostępne są rdzenie Game Boy, Game Boy Advance i NES oraz PPSSPP dla PSP. PPSSPP wymaga testów wydajności i kompatybilności na fizycznym RG40XX H. Kolejne systemy, m.in. SNES i PlayStation, wymagają dodania i przetestowania odpowiednich rdzeni. BIOS-y i ROM-y nie są dołączane do projektu.

Kandydackie obrazy wymagają testów sprzętowych: panel, sterowanie, dźwięk, Wi-Fi, Bluetooth, bateria, uśpienie i stabilność.

NEXUS App Manager ma działający backend CLI do indeksów NEXUS, instalacji, listowania, uruchamiania i usuwania paczek `.nexus`. Oficjalny indeks jest na razie pusty. PortMaster GUI i HarbourMaster są dołączone jako osobny pakiet z przypiętym wydaniem upstream. Wymaga to jeszcze testu na fizycznym RG40XX H. Weryfikacja podpisów indeksów NEXUS pozostaje do wykonania. Zobacz [docs/APP_MANAGER.md](docs/APP_MANAGER.md) i [docs/REPOSITORIES.md](docs/REPOSITORIES.md).

## Ważne przed testem

U-Boot próbuje automatycznie rozpoznać typ DRAM i panel przez PE6. Przy niejednoznacznym odczycie wybierany jest wariant panelu V2. Nadal trzeba potwierdzić poprawność wykrywania na fizycznych rewizjach RG40XX H. Układ A/B i rollback nie zostały jeszcze sprawdzone przez rzeczywistą awarię startu. Obraz pozostaje eksperymentalny i nie jest stabilnym wydaniem.

## Dokumentacja
- [Język i lokalizacja](docs/LOCALIZATION.md)
- [Architektura](docs/ARCHITECTURE.md)
- [Audyt sprzętu](docs/HARDWARE_AUDIT.md)
- [Stos sprzętowy](docs/HARDWARE_STACK.md)
- [Pochodzenie DTB](docs/DEVICE_TREE_PROVENANCE.md)
- [Kernel patches](docs/KERNEL_PATCHES.md)
- [Launcher](docs/LAUNCHER.md)
- [Rdzenie emulatorów](docs/CORES.md)
- [Sieć i audio](docs/NETWORK_AUDIO.md)
- [Katalog repozytoriów](docs/REPOSITORIES.md)
- [Macierz oprogramowania i zgodności H700](docs/SOFTWARE_MATRIX.md)
- [Usługi opcjonalne i dodatkowe emulatory](docs/OPTIONAL_COMPONENTS.md)
- [NEXUS App Manager](docs/APP_MANAGER.md)
- [Łańcuch rozruchu](docs/BOOT_CHAIN.md)
- [Konfiguracja VM](docs/VM_SETUP.md)
- [Plan rozwoju](docs/ROADMAP.md)
- [Plan testów](docs/TEST_PLAN.md)
- [Licencje](docs/LICENSING.md)

## Wkład
Zobacz [CONTRIBUTING.md](CONTRIBUTING.md).
