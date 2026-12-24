# Macierz oprogramowania NEXUS OS

Ten dokument i plik `configs/software-matrix.json` porządkują programy widoczne w katalogu źródeł. Macierz jest opisem planu i zgodności, a nie listą gotowych instalatorów. NEXUS App Manager 0.1.0 nadal instaluje wyłącznie paczki z indeksów NEXUS.

## Statusy

| Status | Znaczenie |
|---|---|
| included | Pakiet lub komponent jest już obecny w konfiguracji źródeł NEXUS; nie oznacza jeszcze potwierdzonego działania na fizycznej konsoli. |
| experimental | Pakiet istnieje, ale wymaga testów na RG40XX H. |
| candidate | Kandydat do kompilacji lub integracji. |
| planned | Integracja zaplanowana, ale nieukończona. |
| host_only | Narzędzie dla komputera serwisowego, nie dla konsoli. |
| reference_only | Materiał referencyjny; nie instalować bezpośrednio. |
| blocked | Brak potwierdzonego źródła lub blokada bezpieczeństwa. |

## Zawartość

### Emulatory i rdzenie

RetroArch, Gambatte, mGBA i FCEUmm są obecnie ujęte jako komponenty NEXUS. PPSSPP ma pakiet standalone, ale wymaga testów wydajnościowych. Flycast, MAME i DOSBox Staging są kandydatami. DuckStation pozostaje referencją ze względu na wymagania. Dolphin i PCSX2 nie są realistycznym celem wydajnościowym dla H700.

### Porty i silniki gier

PortMaster oraz PortMaster Runtimes wymagają adaptera i izolowanych runtime'ów. Każdy port trzeba oceniać osobno. Godot i LÖVE pozostają źródłami silników; pełny edytor Godot nie jest przeznaczony do pracy na konsoli.

### Grafika i interfejs

SDL2/SDL3, Linux Kernel i Mesa/Panfrost należą do stosu systemowego. RetroArch Assets, EmulationStation i Skraper są osobnymi elementami. Skraper traktujemy jako narzędzie hosta do przygotowywania metadanych. Xfce może być osobnym profilem desktopowym, ale nie powinien być domyślną częścią obrazu 1 GB RAM.

### Narzędzia systemowe

OpenSSH, Syncthing, aria2, yt-dlp, rclone i File Browser są opcjonalne. Usługi sieciowe mają być wyłączone domyślnie albo uruchamiane na żądanie. Trzeba uwzględnić pamięć, baterię, miejsce na karcie i bezpieczeństwo dostępu.

### Narzędzia komputera serwisowego

scrcpy służy do obsługi telefonów Android z komputera. Nie steruje bezpośrednio RG40XX H. Universal ROM Tools zostało uwzględnione jako nierozpoznana pozycja z materiału źródłowego, ale bez potwierdzonego linku nie będzie pobierane ani instalowane.

## Ważne ograniczenie sprzętowe

H700 ma cztery rdzenie Cortex-A53 i 1 GB RAM. Architektura ARM64 sama w sobie nie gwarantuje wydajności. Nie należy obiecywać płynnego działania emulatora tylko dlatego, że da się go skompilować. Każdy nowy emulator i port musi przejść testy CPU, GPU, pamięci, sterowania, dźwięku i temperatury na urządzeniu.

ROM-y, BIOS-y, obrazy gier i komercyjne zasoby graficzne nie są dołączane do NEXUS OS.


## Tiny Scraper

Tiny Scraper (Julioevm) to narzędzie kierowane do urządzeń Anbernic RGXX, w tym RG40XX H. Pobiera okładki i grafiki z ScreenScraper. Jest innym projektem niż Skraper i Skyscraper. W NEXUS OS ma status kandydata do adaptacji: wymagane jest dostosowanie ścieżek, zależności Pythona, SDL2/Pillow i sposobu obsługi kontrolera. Gotowego archiwum dla stock firmware nie należy instalować bezpośrednio.


## Dodatkowe wpisy emulatorów i usług

Macierz zawiera osobne pozycje Libretro Cores i Libretro Buildbot. Rdzenie używane przez NEXUS powinny być budowane pod docelowe ABI. Buildbot jest katalogiem gotowych kompilacji, a nie gwarancją, że pobrany plik będzie zgodny z systemem.

Usługi użytkowe:
- Syncthing synchronizuje wybrane pliki i zapisy.
- OpenSSH zapewnia administrację zdalną, ale pozostaje wyłączony domyślnie.
- File Browser udostępnia zarządzanie plikami przez WWW; wymagane jest uwierzytelnianie.
- aria2 obsługuje pobieranie plików.
- yt-dlp obsługuje materiały z serwisów, które narzędzie aktualnie wspiera; użycie musi respektować prawo i regulaminy serwisów.
- rclone obsługuje transfer i synchronizację z usługami chmurowymi.

PortMaster i PortMaster Runtimes są dwoma osobnymi wpisami. Adapter PortMaster musi rozwiązywać zależności i dobierać runtime'y zgodne z H700. Nie oznacza to jeszcze, że natywny adapter został zaimplementowany.
