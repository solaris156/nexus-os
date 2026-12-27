# Status walidacji sprzętowej RG40XX H

## Co jest przygotowane w kodzie

- Obrazy rozdzielone na cztery kombinacje: LPDDR3/original panel, LPDDR3/v2 panel, LPDDR4/original panel i LPDDR4/v2 panel.
- Skrypt startowy sprawdza, czy wybrany wariant panelu i DRAM jest obsługiwany oraz czy odpowiadający mu DTB znajduje się na partycji boot.
- Konfiguracja Buildroot zawiera pakiety WPA supplicant, firmware Realtek rtw88, firmware Bluetooth Realtek, BlueZ, OpenSSH server, parted i resize2fs.
- Partycja userdata jest rozszerzana do końca karty SD przed montowaniem.

## Blokery przed użyciem obrazu na urządzeniu

1. **Rewizja pamięci RAM i panelu musi być odczytana z konkretnego RG40XX H.** Nie wybieraj obrazu na podstawie samej nazwy modelu.
2. **Profile DRAM w U-Boot wymagają potwierdzenia.** Aktualne defconfigi bazują na konfiguracjach nazwanych `anbernic_rg35xx_h700_*` i ustawiają domyślne drzewo `sun50i-h700-anbernic-rg35xx-2024`. Sam fakt, że budują się dla H700, nie dowodzi zgodności timingów z każdą rewizją RG40XX H.
3. **U-Boot, TF-A i suspend stub wymagają pełnej kontroli pochodzenia i sum kontrolnych.** W pakiecie nie ma jeszcze kompletnego pliku `nexus-uboot-h700.hash`; nie należy promować tych binariów jako wydania produkcyjnego.
4. **Wi-Fi i Bluetooth wymagają testu na fizycznym urządzeniu.** Włączenie pakietów i firmware w rootfs nie potwierdza jeszcze, że moduł, firmware i sekwencja zasilania są zgodne.
5. **Obrazy są kandydatami eksperymentalnymi.** CI może potwierdzić kompilację i strukturę plików, ale nie może potwierdzić startu ekranu, kontrolerów, dźwięku, suspend/resume ani działania radia.

## Warunek dopuszczenia do testu

Najpierw odczytaj rewizję DRAM i panelu z działającego systemu producenta lub innego sprawdzonego firmware. Następnie wybierz dokładnie odpowiadający jej obraz. Przed zapisem wykonaj kopię karty SD. Nie flashuj obrazu, jeśli identyfikacja jest niepewna.
