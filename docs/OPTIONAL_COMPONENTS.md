# Usługi sieciowe i dodatkowe emulatory

Dokument określa zakres integracji opcjonalnych komponentów dla Anbernic RG40XX H. Wpis w katalogu źródeł lub macierzy oprogramowania nie oznacza jeszcze gotowego pakietu ani potwierdzonego działania na konsoli.

## Usługi opcjonalne

| Komponent | Funkcja | Docelowa integracja | Zasady |
|---|---|---|---|
| Syncthing | Synchronizacja plików i zapisów gier | Usługa ARM64 uruchamiana na żądanie | Synchronizować wyłącznie wybrane katalogi w /userdata; ograniczyć skanowanie i transfer w tle ze względu na 1 GB RAM i baterię. |
| OpenSSH | Klient SSH do połączeń wychodzących | Włączony w konfiguracji Buildroot jako klient; serwer sshd pozostaje wyłączony | Klient może łączyć się z innymi urządzeniami. Serwer zdalnego dostępu wymaga osobnego wdrożenia kluczy, konfiguracji i kontrolowanego startu. |
| File Browser | Zarządzanie plikami przez przeglądarkę | Opcjonalna usługa WWW | Wymagane uwierzytelnianie, silne hasło, ograniczony katalog bazowy /userdata i wyłączony dostęp z Internetu. |
| aria2 | Pobieranie HTTP/HTTPS, FTP i innych obsługiwanych źródeł | Narzędzie CLI i opcjonalny daemon | Katalog docelowy na /userdata; limity zadań, transferu i miejsca. RPC nie może nasłuchiwać publicznie. |
| yt-dlp (t-dl) | Pobieranie materiałów z obsługiwanych serwisów | Opcjonalne narzędzie CLI | Wymaga aktualizacji ze względu na zmiany serwisów. Użytkownik odpowiada za zgodność z prawem, prawami autorskimi i regulaminem serwisu. |
| rclone | Transfer i synchronizacja z usługami chmurowymi | Opcjonalne narzędzie CLI | Konfiguracje i tokeny wyłącznie lokalnie w /userdata/system; nigdy w repozytorium ani obrazie systemu. |

Żadna z tych usług nie powinna startować automatycznie w domyślnej konfiguracji. Należy dodać osobne przełączniki w ustawieniach NEXUS, status usługi, kontrolę start/stop oraz czytelne informacje o zużyciu pamięci i miejsca. Usługi nie mogą synchronizować ani modyfikować partycji systemowej.

## Emulatory i źródła

| Projekt | Platforma | Kierunek dla RG40XX H |
|---|---|---|
| RetroArch | Frontend | Już obecny jako pakiet NEXUS; dalszy rozwój konfiguracji i rdzeni. |
| Libretro Cores | Rdzenie emulacji | Budować osobno dla ARM64 i ABI NEXUS; obecne rdzenie: Gambatte, mGBA i FCEUmm. |
| Libretro Buildbot | Gotowe kompilacje rdzeni | Katalog źródeł binarnych, nie bezpośredni instalator. Każdy artefakt wymaga kontroli ABI, libc, architektury i zależności. |
| PPSSPP | PSP | Pakiet NEXUS już dodany; wymaga testów wydajności, sterowania i renderera na urządzeniu. |
| Flycast | Dreamcast / Naomi | Priorytetowy kandydat do kompilacji ARM64 i testów GLES/Panfrost. |
| MAME | Automaty | Kandydat; preferować ograniczony zestaw i lekkie konfiguracje zamiast pełnego, ciężkiego builda. |
| DOSBox Staging | DOS | Kandydat do kompilacji ARM64; sprawdzić audio, mapowanie kontrolera i wydajność. |
| DuckStation | PlayStation | Eksperymentalna ocena wymagań CPU/GPU i backendu graficznego; bez deklaracji płynnej emulacji. |
| Dolphin | GameCube / Wii | Źródło referencyjne. H700 i 1 GB RAM nie są realistycznym celem dla użytecznej emulacji tych platform. |
| PCSX2 | PlayStation 2 | Źródło referencyjne, nie planować jako emulatora działającego na RG40XX H. |

## Zasady wdrażania

1. Najpierw przygotować pakiety Buildroot lub kontrolowane paczki NEXUS dla ARM64. Nie kopiować binariów z innych dystrybucji.
2. Przypinać wersje i sumy kontrolne; sprawdzać licencje oraz zależności.
3. Nie dołączać ROM-ów, BIOS-ów ani komercyjnych danych gier.
4. Usługi sieciowe instalować jako opcjonalne komponenty, wyłączone domyślnie.
5. Testować na fizycznym RG40XX H: pamięć RAM, obciążenie CPU, temperaturę, baterię, sieć, audio, sterowanie i stabilność.
6. Rozdzielać statusy: źródło skatalogowane, pakiet skompilowany, uruchomiony na urządzeniu i przetestowany. Nie utożsamiać tych etapów.

## Kolejność prac

1. Dokończyć bezpieczny tryb serwera SSH: generowanie host keys, logowanie kluczami i start wyłącznie na żądanie. Klient OpenSSH jest już włączony.
2. aria2 i rclone jako narzędzia CLI.
3. Syncthing po pomiarach pamięci i wpływu na baterię.
4. File Browser po wdrożeniu uwierzytelniania i ograniczenia katalogu.
5. yt-dlp z kontrolowanym mechanizmem aktualizacji.
6. Flycast, DOSBox Staging i wybrane konfiguracje MAME.
7. DuckStation jako eksperyment; Dolphin i PCSX2 pozostają referencyjne.

## Status

To specyfikacja integracji i priorytetów. Nie oznacza, że wymienione usługi i emulatory są już zbudowane lub dostępne w menu NEXUS OS. Aktualny stan pakietów należy sprawdzać w `configs/software-matrix.json` oraz `external/configs/nexus_rg40xx_h_defconfig`.
