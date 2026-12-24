# Katalog źródeł NEXUS OS

Status dokumentu: katalog kandydacki. Obecność źródła nie oznacza automatycznej zgodności ani prawa do redystrybucji jego plików.

## Zasady

NEXUS OS może korzystać z wielu źródeł, ale nie może bezwarunkowo instalować dowolnych paczek z innych dystrybucji. RG40XX H ma Allwinner H700, ARM64 i ograniczone zasoby. Każdy artefakt musi przejść kontrolę architektury, ABI, zależności, licencji, pochodzenia i zgodności z wersją NEXUS OS.

Katalog `configs/repositories.json` jest źródłem danych dla przyszłego NEXUS Repository Manager. Pola `integration` i `status` określają sposób użycia źródła:

- `native_adapter`: integracja przez dedykowany adapter, np. PortMaster.
- `source_build`: pobranie kodu i kompilacja dla NEXUS OS.
- `metadata_only`: pobieranie metadanych; artefakty wymagają osobnej weryfikacji.
- `reference_only`: dokumentacja i analiza; bez automatycznego importu.
- `manual_review`: wymagany przegląd człowieka przed udostępnieniem.

## Źródła

### Firmware i projekty dla H700

| Źródło | Rola w NEXUS OS | Sposób wykorzystania |
|---|---|---|
| Anbernic StockOS Modification | Przykłady konfiguracji H700, skrypty i modyfikacje | Analiza i selektywny port; nie kopiować całego systemu |
| muOS / MustardOS | Rozwiązania dla handheldów, dodatki i konfiguracje | Analiza, portowanie po audycie licencji i ABI |
| KNULLI | Konfiguracje sprzętu, EmulationStation, skrypty i pakiety | Analiza/portowanie; nie mieszać binariów systemowych |
| ROCKNIX | Kernel, sterowniki, pakiety i konfiguracje handheldów | Źródło wiedzy i kodu; sprawdzić zgodność H700 |
| Batocera Linux | Poprawki H700, emulatory, skrypty i integracje | Źródło kodu; każdą łatkę przypiąć do wersji |
| MinUI | Minimalistyczne UI i koncepcje obsługi | Inspiracja i analiza licencji |

### Gry i porty

| Źródło | Rola | Sposób wykorzystania |
|---|---|---|
| PortMaster | Katalog portów i runtime | Dedykowany adapter; sprawdzanie wymagań konkretnego portu |
| PortMaster runtimes | Biblioteki wymagane przez porty | Wersjonowane runtime'y, bez nadpisywania bibliotek bazowych |
| Godot | Silnik gier | Kompilacja ARM64; ocena wydajności i pamięci |
| LÖVE | Silnik 2D | Kompilacja ARM64 i paczki aplikacji |
| SDL | Biblioteka multimedialna | Zależność systemowa; utrzymywać zgodność ABI |

### Emulacja

| Źródło | Rola | Sposób wykorzystania |
|---|---|---|
| RetroArch | Frontend emulacji | Pakiet NEXUS utrzymywany w projekcie |
| Libretro cores | Rdzenie emulatorów | Dobierać rdzenie per platforma i licencja |
| Libretro buildbot | Gotowe kompilacje rdzeni | Tylko po sprawdzeniu ABI/architektury; preferować własny build |
| PPSSPP | Emulator PSP | Pakiet NEXUS; testy wydajności na H700 |
| Flycast | Dreamcast/NAOMI | Kandydat do kompilacji i testów |
| MAME | Automaty i klasyczne systemy | Wybrać lekkie warianty i sprawdzić wymagania |
| DOSBox Staging | DOS | Kandydat do kompilacji ARM64 |
| DuckStation | PlayStation | Kandydat eksperymentalny; sprawdzić wymagania GLES i CPU |
| Dolphin | GameCube/Wii | Źródło referencyjne; RG40XX H nie jest docelowo wydajną platformą |
| PCSX2 | PlayStation 2 | Źródło referencyjne; nie traktować jako realnej opcji dla H700 |

### Grafika, multimedia i środowisko

| Źródło | Rola | Sposób wykorzystania |
|---|---|---|
| Linux kernel | Kernel i sterowniki | Własna, przypięta konfiguracja H700 |
| Mesa | OpenGL ES, Panfrost | Własny build dopasowany do kernela |
| freedesktop.org | DRM, Wayland i biblioteki | Wybierać wyłącznie wymagane komponenty |
| SDL | Obsługa wejścia, obrazu i audio | Wersje zgodne z pakietami NEXUS |
| RetroArch assets | Ikony i zasoby UI | Weryfikacja licencji zasobów |
| EmulationStation | Frontend i motywy | Integracja po audycie zależności |
| Skraper / scraper tools | Metadane i grafiki gier | Źródła metadanych konfigurowane przez użytkownika |

### Narzędzia systemowe i sieciowe

| Źródło | Rola | Sposób wykorzystania |
|---|---|---|
| OpenSSH | Zdalna administracja | Opcjonalny moduł, domyślnie wyłączony |
| Syncthing | Synchronizacja danych | Opcjonalna aplikacja, ograniczona konfiguracja |
| rclone | Integracje z chmurami | Opcjonalna aplikacja |
| aria2 | Pobieranie plików | Opcjonalne narzędzie |
| File Browser | Zarządzanie plikami przez WWW | Opcjonalny serwer; domyślnie wyłączony |
| yt-dlp | Narzędzie pobierania multimediów | Opcjonalne; zgodność z prawem i warunkami usług po stronie użytkownika |

## Zasady bezpieczeństwa i aktualizacji

1. Nie instalować bezpośrednio pakietów Debian/Ubuntu, muOS, KNULLI, ROCKNIX ani Batocera w systemie bazowym. Mogą mieć inne ABI, biblioteki, układ katalogów i skrypty startowe.
2. Preferować kompilację ze źródeł w kontrolowanym środowisku Buildroot.
3. Dla binariów wymagać ARM64, zgodnego ABI, znanych zależności i jawnego źródła.
4. Weryfikować SHA-256; podpisy kryptograficzne sprawdzać, jeśli upstream je publikuje. Sama suma kontrolna pobrana z tego samego niezaufanego serwera nie potwierdza autentyczności.
5. Przypinać wersje, tagi lub commity. Nie budować wydań produkcyjnych z ruchomego `latest`/branch.
6. Przed redystrybucją sprawdzić licencję kodu, bibliotek, grafik, fontów i danych. ROM-y, BIOS-y i komercyjne zasoby nie są dystrybuowane przez NEXUS OS.
7. Instalować aplikacje na partycji danych, z manifestem plików i możliwością odinstalowania. Nie pozwalać aplikacji nadpisywać kernela, bootloadera ani bibliotek bazowych.
8. Aktualizacje systemu i aktualizacje aplikacji muszą być rozdzielone. Aktualizacja repozytorium aplikacji nie może automatycznie aktualizować firmware.
9. Każde źródło zewnętrzne ma stan: enabled/disabled, ostatnia synchronizacja, wynik weryfikacji i wersja manifestu.
10. Nowe źródła dodane przez użytkownika są domyślnie niezaufane i wymagają jawnego zatwierdzenia.

## Plan implementacji

1. Utrzymywać katalog źródeł jako JSON w repozytorium NEXUS OS.
2. Dodać walidator schematu i test CI.
3. Zaimplementować adapter PortMaster jako pierwszy adapter zewnętrzny.
4. Dodać instalator paczek NEXUS z manifestem, sumą kontrolną, zależnościami i rollbackiem.
5. Następnie dodać katalog rdzeni Libretro oraz źródła metadanych.
6. Dopiero po testach wprowadzać kolejne adaptery i automatyczne aktualizacje.

## Oficjalne adresy

Pełne adresy i typy źródeł są utrzymywane w `configs/repositories.json`. Przed uruchomieniem automatycznego pobierania należy sprawdzić aktualność adresu, dostępność API i warunki licencyjne danego projektu.


## Dodatkowe źródła z materiału użytkownika

| Źródło | Rola | Status w NEXUS OS |
|---|---|---|
| RetroPie Setup | Skrypty instalacyjne, integracja emulatorów i frontendów | Wyłącznie źródło referencyjne. Nie uruchamiać instalatora RetroPie bezpośrednio w NEXUS; wybierać i portować pojedyncze moduły. |
| scrcpy | Wyświetlanie i sterowanie telefonem Android z komputera | Narzędzie hosta, nie aplikacja dla RG40XX H. Przydatne na komputerze serwisowym, ale nie jest elementem systemu konsoli. |
| Xfce | Opcjonalne środowisko graficzne | Kandydat eksperymentalny. Nie włączać domyślnie ze względu na 1 GB RAM, mały ekran i koszt zasobów. |
| Universal ROM Tools | Narzędzia do zarządzania biblioteką ROM-ów | Wpis referencyjny bez adresu źródłowego. Nie pobierać ani nie instalować, dopóki nie zostanie ustalony oficjalny projekt. |

### Rozróżnienie: źródła, aplikacje i pakiety

Katalog w `configs/repositories.json` opisuje projekty, z których można czerpać kod, dokumentację lub metadane. Nie jest on sam w sobie katalogiem gotowych instalatorów. NEXUS App Manager 0.1.0 instaluje wyłącznie paczki z indeksów w formacie NEXUS. Nie należy traktować wpisu `source_build`, `reference_only` ani `manual_review` jako zgody na instalację gotowego pliku binarnego.

W szczególności:

- PortMaster wymaga dedykowanego adaptera i sprawdzania zależności każdego portu.
- RetroPie, muOS, KNULLI, ROCKNIX i Batocera pozostają źródłami referencyjnymi; ich skrypty i pakiety nie mogą być uruchamiane bezpośrednio na NEXUS.
- scrcpy działa na komputerze sterującym i obsługuje urządzenia Android, a nie konsolę RG40XX H.
- Xfce może być osobnym wariantem desktopowym, ale nie powinien być częścią domyślnego obrazu.
- Universal ROM Tools pozostaje pozycją nierozpoznaną do czasu potwierdzenia oficjalnego adresu.



### Tiny Scraper (Anbernic RGXX)

Oficjalne repozytorium: https://github.com/Julioevm/tiny-scraper

Tiny Scraper jest lekkim narzędziem dla konsol Anbernic RGXX, które pobiera okładki i grafiki gier z ScreenScraper. Projekt wymienia RG40XX H na liście obsługiwanych urządzeń. W NEXUS OS pozycja ma status kandydata do adaptacji. Przed przygotowaniem paczki trzeba sprawdzić wersję Pythona, SDL2/Pillow, obsługę kontrolera, układ katalogów ROM oraz sposób przechowywania danych logowania do ScreenScraper.

Nie należy zakładać, że ZIP przygotowany dla stock firmware zadziała bez zmian w NEXUS OS. Dane logowania ScreenScraper powinny być przechowywane lokalnie z ograniczonymi uprawnieniami i nigdy nie trafiać do publicznego repozytorium.


## Pakiety i usługi wskazane do katalogu NEXUS

| Projekt | Zastosowanie | Plan dla RG40XX H |
|---|---|---|
| Syncthing | Synchronizacja plików i zapisów | Opcjonalna usługa, uruchamiana na żądanie |
| OpenSSH | Zdalny dostęp | Wyłączony domyślnie, dostęp kluczami SSH |
| File Browser | Zarządzanie plikami przez przeglądarkę | Opcjonalny serwer WWW, uwierzytelnianie obowiązkowe |
| aria2 | Pobieranie plików | Opcjonalne narzędzie z limitami |
| yt-dlp | Pobieranie materiałów z obsługiwanych serwisów | Opcjonalne narzędzie CLI, używane zgodnie z prawem i regulaminami |
| rclone | Synchronizacja z usługami chmurowymi | Opcjonalne, tokeny przechowywane lokalnie |
| RetroArch | Frontend emulatorów | Pakiet budowany dla NEXUS |
| Libretro Cores | Rdzenie emulatorów | Budowane oddzielnie dla ARM64/H700; obecne: Gambatte, mGBA, FCEUmm |
| Libretro Buildbot | Gotowe kompilacje | Źródło referencyjne; binaria wymagają kontroli ABI i zależności |
| PPSSPP | Emulator PSP | Pakiet NEXUS, status eksperymentalny |
| Dolphin, DuckStation, PCSX2, Flycast, MAME, DOSBox Staging | Emulacja kolejnych platform | Kandydaci/referencje; zgodność i wydajność oceniane osobno |
| PortMaster | Porty gier | Natywny adapter NEXUS do przygotowania |
| PortMaster Runtimes | Zależności portów | Wersjonowane runtime'y, osobno od rootfs |

Wszystkie usługi sieciowe mają być opcjonalne. OpenSSH i File Browser nie mogą być wystawione publicznie bez dodatkowego zabezpieczenia. Syncthing i rclone powinny synchronizować tylko wybrane katalogi użytkownika, nie partycje systemowe.
