# Menu główne NEXUS OS

Menu NEXUS OS jest aplikacją SDL2/KMS przeznaczoną dla ekranu 640 × 480 konsoli Anbernic RG40XX H. Interfejs NEXUS jest wyświetlany po polsku.

## Działanie
- Uruchamia się bezpośrednio przez DRM/KMS, bez X11 i Wayland.
- Odczytuje listę platform z pliku /etc/nexus/systems.conf.
- Wyszukuje gry w katalogach /userdata/roms/<identyfikator-platformy>.
- Obsługuje kontroler konsoli oraz klawiaturę podczas prac rozwojowych.
- Uruchamia RetroArch z przypisanym rdzeniem, jeśli plik rdzenia jest dostępny.
- Wyświetla poziom naładowania baterii w procentach w górnym pasku; podczas ładowania pokazuje również status ładowania.
- Odczytuje poziom baterii z interfejsu systemowego Linux `/sys/class/power_supply` i odświeża go co około 60 sekund (1 minutę).
- Wyświetla `Bateria: --`, jeśli sterownik nie udostępnia poziomu naładowania.
- Wyświetla potwierdzenie przed wyłączeniem konsoli.
- Zawiera pozycję Aplikacje, która otwiera menedżer aplikacji NEXUS.
- Zawiera pozycję PortMaster, która uruchamia oryginalny interfejs PortMaster.
- Zawiera pozycję Porty gier, która skanuje zainstalowane skrypty `.sh` w `/userdata/roms/ports`.
- Przed uruchomieniem emulatora, portu lub zewnętrznego interfejsu SDL launcher zwalnia ekran DRM/KMS, a po zakończeniu odtwarza własne okno.
- Jeśli launcher zakończy się awarią, skrypt startowy zapisuje zdarzenie i ponawia uruchomienie po 2 sekundach.

## Sterowanie
- Krzyżak kierunkowy: poruszanie się po menu.
- A / Enter: wybór platformy lub uruchomienie gry.
- B / Escape: powrót do poprzedniego ekranu.
- START / P: wyświetlenie pytania o wyłączenie konsoli.
- W menedżerze aplikacji: A / Enter instaluje pakiet, X / R odświeża katalog, T / L1 przełącza katalog NEXUS/PortMaster, P / Y uruchamia oryginalny interfejs PortMaster, B / Escape wraca do menu.
- W pytaniu o wyłączenie: A / Enter potwierdza, B / Escape anuluje.

Mapowanie przycisków należy jeszcze sprawdzić na fizycznej konsoli. Obsługa klawiatury służy przede wszystkim do testów.

## PortMaster

Pozycja **Porty gier** pokazuje skrypty `.sh` z `/userdata/roms/ports`. Wybrany skrypt jest uruchamiany przez `/bin/sh`. Katalog jest ograniczony do portów z partycji użytkownika; launcher odrzuca dowiązania symboliczne i pliki spoza tego katalogu.

## Dostępne platformy
- Nintendo Game Boy i Game Boy Color: Gambatte.
- Nintendo Game Boy Advance: mGBA.
- Nintendo Entertainment System (NES): FCEUmm.
- PlayStation Portable (PSP): PPSSPP, jako osobny emulator.

## Katalogi gier
- /userdata/roms/gb
- /userdata/roms/gba
- /userdata/roms/nes
- /userdata/roms/psp

Opcjonalne pliki BIOS dla Game Boy należy umieścić w /userdata/bios. NEXUS OS nie zawiera gier, plików BIOS ani materiałów chronionych prawem autorskim.

## Druga karta microSD

NEXUS może wykryć katalogi gier na karcie w drugim slocie RG40XX H. Obsługiwane
są popularne nazwy katalogów:
- `Roms/<system>` — PaperPlane;
- `roms/<system>` — ROCKNIX/KNULLI;
- `ROMS/<SYSTEM>` — układ spotykany w muOS.

Karta jest montowana wyłącznie do odczytu w `/mnt/nexus-sd2`. NEXUS nie
zmienia jej plików, nie naprawia systemu plików i nie zapisuje na niej stanów
gry. Zapisy i BIOS pozostają w `/userdata`.

Po włożeniu karty po uruchomieniu menu naciśnij **R** na klawiaturze lub
**X** na kontrolerze, aby ponownie wykryć kartę i odświeżyć listę gier.
Dostępne polecenia: `nexus-sd2 status|scan|stop`.

## Profil wydajności podczas gry

Przed uruchomieniem emulatora NEXUS próbuje przełączyć CPU na dostępny
governor `schedutil` (awaryjnie `performance`) oraz GPU na
`simple_ondemand` (awaryjnie `performance`). Po wyjściu z gry przywraca
wcześniejsze ustawienia. Nie ustawia częstotliwości ani napięć i pomija
interfejsy, które nie udostępniają danego governora.

Polecenia diagnostyczne: `nexus-performance status` oraz
`nexus-performance restore`. Rzeczywisty wpływ na temperaturę, baterię i
płynność wymaga pomiarów na konsoli.

## Syncthing po zakończeniu gry

Jeśli opcjonalny pakiet Syncthing jest zainstalowany i użytkownik uruchomi
go poleceniem `nexus-syncthing start`, można włączyć skanowanie folderów
po wyjściu z emulatora:

```sh
nexus-syncthing scan-on-exit on
nexus-syncthing status
```

Wyłączenie: `nexus-syncthing scan-on-exit off`. Sam Syncthing nie startuje
automatycznie i nie jest włączony domyślnie. Skanowanie jest wywoływane
wyłącznie po opt-in; nie uruchamia synchronizacji na karcie SD2 montowanej
przez NEXUS tylko do odczytu.


## Wznawianie i przełączanie gier

Launcher zapisuje ostatnią grę w `/userdata/system/last-game`. Kafelek
**Wznów ostatnią grę** uruchamia ten sam tytuł. RetroArch ma włączone
automatyczne zapisywanie i ładowanie stanu.

Podczas gry kombinacja **L3 + R3** otwiera menu RetroArch. Historia pozwala
wybrać inną grę bez zamykania procesu emulatora. Z poziomu SSH można użyć
`nexus-game-switcher status`, `nexus-game-switcher menu` lub
`nexus-game-switcher load <system-id> <core.so> <rom>`.

## Uśpienie

W menu głównym **GUIDE** na kontrolerze lub **S** na klawiaturze wyświetla
potwierdzenie. Polecenie `nexus-suspend` wymaga trybu `deep` w kernelu.
