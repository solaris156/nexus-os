# Zewnętrzna baza sprzętowa

## Przypięte źródło

- Projekt: https://github.com/pvaibhav/BaseOS
- Linia: `stable`
- Wydanie: `v1.7.2`
- Commit: `7034be106eb32eee4979056f6bfa5fe63c10f75d`
- Submodule: `upstream/BaseOS`

Commit jest przypięty jako gitlink. Samo dodanie submodułu nie oznacza jeszcze, że obraz NEXUS jest budowany. To kontrolowany punkt odniesienia do audytu i integracji.

## Dlaczego v1.7.2

BaseOS deklaruje wsparcie dla RG40XX H i minimalny BusyBox rootfs, a wydanie v1.7.2 zostało opublikowane 23 grudnia 2026 r. Linia `stable` wskazuje na ten release. Daje to powtarzalny punkt startowy zamiast śledzenia ruchomego `main`.

## Kernel mainline

Eksperymentalna gałąź BaseOS `feature/mainline-kernel` pozostaje osobnym kandydatem badawczym. Nie zastępujemy nią stabilnej bazy, dopóki testy sprzętu nie potwierdzą ekranu, GPU, dźwięku, Wi-Fi/Bluetooth, uśpienia, drugiego slotu SD i czasu pracy na baterii.

## Licencje i firmware

Przed przygotowaniem obrazu dystrybucyjnego należy zachować licencje BaseOS i wszystkich komponentów zewnętrznych. Firmware, kernel, bootloader i inne składniki pochodzące z obrazów Anbernic mają własne warunki; licencja MIT projektu BaseOS ich nie zastępuje. Należy sprawdzić `THIRD-PARTY-LICENSES.md` oraz pliki licencyjne dołączane do konkretnego wydania.

## Kolejny krok

Przygotować odtwarzalny build RG40XX H z przypiętego submodułu, a następnie dołączyć NEXUS Launcher i katalog emulatorów jako osobną warstwę. Do czasu przejścia testów bazowy obraz BaseOS nie jest jeszcze wydaniem NEXUS OS.
