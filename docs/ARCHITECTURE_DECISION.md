# NEXUS OS: decyzja architektoniczna dla RG40XX H

## Cel

NEXUS OS ma być lekkim systemem do grania dla Anbernic RG40XX H (Allwinner H700, Cortex-A53, Mali-G31 MP2, 1 GB RAM). Priorytetem są płynność emulacji, krótki czas uruchamiania, niskie zużycie pamięci i stabilna obsługa sprzętu.

## Kierunek bazowy

Jako pierwszy kandydat do fundamentu przyjmujemy BaseOS (projekt pvaibhav/BaseOS), a nie pełną dystrybucję desktopową ani rozbudowany obraz Batocery.

Uzasadnienie:
- BaseOS jest przeznaczony dla urządzeń Anbernic H700, w tym RG40XX H.
- Używa minimalnego środowiska BusyBox i przekazuje sterowanie wybranemu frontendowi.
- Zapewnia obsługę podstawowych elementów sprzętu: ekranu, dźwięku, sterowania, Wi-Fi, Bluetooth, HDMI i uśpienia.
- Ogranicza liczbę procesów działających w tle.
- Pozwala zbudować własny frontend bez narzucania ciężkiego środowiska graficznego.

Dokumentacja i źródła upstream:
- https://github.com/pvaibhav/BaseOS
- https://github.com/pvaibhav/BaseOS/blob/main/CONTRIBUTING.md

## Kernel i firmware

W pierwszym, stabilnościowym wariancie należy zachować zgodny z urządzeniem kernel, bootloader, Device Tree i sterowniki dostarczane dla H700. Nie należy zakładać, że kernel mainline ma już pełną zgodność ze wszystkimi rewizjami RG40XX H.

Równolegle należy ocenić eksperymentalną gałąź BaseOS `feature/mainline-kernel` oraz rozwiązania ROCKNIX. Mainline może stać się osobnym wariantem po przejściu testów ekranu, GPU, dźwięku, Wi-Fi/BT, drugiego slotu SD, uśpienia i poboru energii.

Wszystkie binarne składniki firmware i sterowników wymagają osobnej ewidencji pochodzenia, licencji i ograniczeń redystrybucji. Nie wolno zakładać, że licencja BaseOS obejmuje firmware Anbernic ani wszystkie dołączane komponenty.

## Zasady wydajności

- Brak XFCE i ciężkiego kompozytora w domyślnym obrazie.
- NEXUS Launcher uruchamiany bezpośrednio po starcie.
- Emulatory uruchamiane na żądanie; nie działają w tle.
- Usługi sieciowe (Syncthing, SSH, File Browser, scraper, netplay) wyłączone lub uśpione, gdy nie są potrzebne.
- Profile CPU/GPU: oszczędny, zrównoważony i wydajnościowy; bez wymuszania maksymalnych zegarów przez cały czas.
- Biblioteka emulatorów podzielona na profile: stabilne, zależne od gry i eksperymentalne.
- XFCE pozostaje opcjonalnym, oddzielnym profilem, a nie częścią domyślnego obrazu.

## Zakres emulatorów

Pełna lista kandydatów znajduje się w `configs/emulator-catalog.json`. Katalog nie oznacza, że każdy emulator jest już zintegrowany ani że każda gra działa z pełną prędkością. Każdy emulator wymaga kompilacji dla AArch64, testu wejścia, dźwięku, grafiki, zapisu stanu i testów wydajności na RG40XX H.

## Bramki jakości

1. Czysty obraz bazowy uruchamia się na RG40XX H.
2. Działają ekran, dźwięk, przyciski, analogi, Wi-Fi, Bluetooth, HDMI, drugi slot SD i uśpienie.
3. Potwierdzono działanie na dostępnych rewizjach panelu i pamięci.
4. Zmierzono czas startu, zużycie RAM, temperatury, pobór energii i stabilność.
5. Dopiero potem dodawane są emulator, frontend i usługi NEXUS.

## Zachowanie dotychczasowych prac

Dotychczasowe gałęzie i PR pozostają nietknięte jako źródło komponentów i porównania. Nowa linia prac jest niezależna. Nie należy scalać jej do `main` przed przejściem testów i przeglądem licencji.
