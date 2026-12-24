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

## Sterowanie
- Krzyżak kierunkowy: poruszanie się po menu.
- A / Enter: wybór platformy lub uruchomienie gry.
- B / Escape: powrót do poprzedniego ekranu.
- START / P: wyświetlenie pytania o wyłączenie konsoli.
- W menedżerze aplikacji: A / Enter instaluje wybrany pakiet, X / R odświeża katalog, P / Y uruchamia PortMaster, B / Escape wraca do menu.
- A / Y: potwierdzenie wyłączenia; B / N: anulowanie.

Mapowanie przycisków należy jeszcze sprawdzić na fizycznej konsoli. Obsługa klawiatury służy przede wszystkim do testów.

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
