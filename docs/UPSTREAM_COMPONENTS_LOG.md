# NEXUS OS — dziennik zapożyczeń i zmian

Ten plik jest obowiązkowym rejestrem pochodzenia komponentów. Każde zapożyczenie z innego projektu musi mieć osobny wpis, zanim zostanie użyte w aktywnym buildzie.

## Ustalony cykl pracy

1. Build NEXUS zatrzymuje się na konkretnym błędzie.
2. Wybieramy działający odpowiednik z projektu obsługującego ten sam sprzęt lub układ H700.
3. Pobieramy komponent **1:1**, bez kosmetycznych zmian i bez przepisywania.
4. Zapisujemy kopię w katalogu upstream/vendor oraz wpis w tym dzienniku: projekt, commit źródłowy, ścieżka, SHA-256 lub Git blob SHA, licencja, cel i status.
5. Wpinamy komponent do NEXUS w możliwie najmniejszym zakresie i uruchamiamy kompilację.
6. Jeśli kompilacja przejdzie, zapisujemy wynik i przechodzimy do następnego elementu systemu.
7. Po uzyskaniu kompletnego, uruchamialnego systemu analizujemy wszystkie wpisy i zastępujemy zapożyczone elementy własnymi implementacjami NEXUS.
8. Każda własna zamiana ma osobny commit i test regresji. W razie regresji wracamy do zachowanej kopii upstream.

Nie kopiujemy całych systemów bez potrzeby. Zapożyczamy konkretny komponent rozwiązujący konkretny problem. Nie nazywamy obrazu innego projektu obrazem NEXUS.

## Statusy wpisów

- `IMPORTED-1TO1`: zachowana oryginalna kopia źródłowa.
- `INTEGRATED`: komponent jest używany w aktywnym buildzie.
- `BUILD-PASSED`: kompilacja z komponentem przeszła.
- `DEVICE-TESTED`: komponent sprawdzony na fizycznym RG40XX H.
- `NEXUS-REPLACED`: zastąpiony własną implementacją, kopia upstream pozostaje w repozytorium.

## Wpis 001 — Batocera H700: HDMI/LCD patch series

- Status: `IMPORTED-1TO1` — kandydat do integracji, jeszcze nieaktywny.
- Projekt: https://github.com/batocera-linux/batocera.linux
- Commit źródłowy: `0692a5b1d1e8db1fb5f1f759e9a295c75ada0732`
- Oryginalna ścieżka: `board/batocera/allwinner/h700/linux_patches/0002-rg35xx-enable-HDMI-LCD.patch`
- SHA źródłowego pliku (Git blob): `01f1b1d7a53e2a7aef5862bd9f63359d3154dc4f`
- Kopia w NEXUS: `external/board/anbernic/rg40xx-h/linux-patches/upstream-batocera-1to1/0002-rg35xx-enable-HDMI-LCD.patch`
- Commit importu do NEXUS: `2cf727cf22c99f9512fe4536b73e4f90a5801b1b`
- Rozmiar: 52 707 bajtów.
- Powód: punkt odniesienia do naprawy obsługi HDMI/LCD i problemów z serią patchy H700.
- Ważna różnica: konfiguracja płyty Batocera wskazuje Linux 7.4.0, podczas gdy bieżąca gałąź NEXUS była przygotowywana dla Linux 7.3.5. Dlatego kopia została zachowana 1:1, ale nie została jeszcze podmieniona w aktywnej serii. Najpierw należy sprawdzić ją na dokładnym źródle kernela lub przełączyć cały zestaw kernela jako spójny upstream stack.
- Nie oznaczono jako `INTEGRATED`, `BUILD-PASSED` ani `DEVICE-TESTED`.

## Dalsze wpisy

Każdy następny komponent z Batocera, ROCKNIX, KNULLI, PaperPlane lub innego projektu otrzymuje kolejny numer i pełne pochodzenie. Nie modyfikować kopii w katalogu `upstream-*-1to1`; zmiany NEXUS przechowywać oddzielnie.
