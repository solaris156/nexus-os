# Integracja PaperPlaneOS: RG40XX H

## Zakres

NEXUS zachowuje własny Buildroot External i kernel Linux 7.3.5. Z PaperPlane
przenosimy opisy paneli LCD i generator firmware, a nie gotowy kernel ani
całą serię patchy z PaperPlane.

Źródło:
- Repozytorium: https://github.com/PaperPlaneOS/paperplane
- Commit: `0ea4e485c7ed91df84a8af4f9077f150ef0f0199`
- Opisy paneli: `devices/rg40xxh/panels/`
- Generator: `tools/make_panel_h700.py`

PaperPlane wskazuje RG40XX H jako obsługiwane urządzenie H700. Jego zestaw
kernelowy bazuje jednak na Linux 7.2, podczas gdy NEXUS buduje Linux 7.3.5.
Dlatego nie kopiujemy automatycznie jego patchy ani kernela.

## Firmware paneli

Pakiet `nexus-panel-firmware` generuje pliki binarne w trakcie budowania
rootfs, osadza je również w kernelu przez `CONFIG_EXTRA_FIRMWARE` i instaluje je do:

- `/lib/firmware/panels/anbernic,rg40xx-panel.panel`
- `/lib/firmware/panels/anbernic,rg40xx-v2-panel.panel`

To ścieżka oczekiwana przez sterownik `panel-mipi-dpi-spi` z poprawki
Batocera przypiętej w NEXUS. Przed kompilacją kernela skrypt budowania uruchamia
cel `linux-extract`, generuje oba pliki w katalogu źródeł Linux i ustawia
`CONFIG_EXTRA_FIRMWARE_DIR=firmware`. Dzięki temu sterownik ma firmware już
podczas wczesnego probe, a pakiet rootfs zapewnia te same pliki w systemie.
Generator zachowuje wersję formatu firmware i dane inicjalizacyjne z opisów PaperPlane.

Oba warianty mają rozdzielczość 640×480 i preferowany zegar 27 MHz, ale
różnią się kontrolerem, sekwencją inicjalizacji, opóźnieniami i flagami
magistrali. Nie wolno zamieniać ich tabel.

## Wybór panelu

NEXUS udostępnia dwa DTB:
- `sun50i-h700-anbernic-rg40xx-h.dtb` — panel oryginalny;
- `sun50i-h700-anbernic-rg40xx-h-v2-panel.dtb` — panel V2.

Wybór przy generowaniu obrazu:
```bash
NEXUS_PANEL=original JOBS=2 make build-rootfs
NEXUS_PANEL=v2 JOBS=2 make build-rootfs
```

Oba DTB są umieszczane na partycji boot. Wygenerowany `nexus-boot.conf`
ustawia domyślny wariant. Można go później zmienić, ustawiając
`h700_model=rg40xx-h` albo `h700_model=rg40xx-h-v2-panel`.

Nie deklarujemy automatycznego wykrywania rewizji LCD. PaperPlane opisuje
odczyt PE6 w swoim loaderze, ale NEXUS nie przenosi tego loadera. Do czasu
wdrożenia i przetestowania takiego mechanizmu użytkownik musi wybrać
właściwy panel. Zły DTB może dać czarny, różowy lub zniekształcony obraz.

## LPDDR3 i LPDDR4

Obecna ścieżka NEXUS buduje oddzielne obrazy z właściwymi wariantami U-Boot
SPL dla LPDDR3 i LPDDR4. Obraz LPDDR3 otrzymuje dodatkowo overlay Device Tree
dla ustawień DRAM. To nie jest automatyczne rozpoznawanie pamięci przez
PaperPlane loader: przed użyciem obrazu trzeba ustalić typ pamięci i wybrać
odpowiedni wariant.

## Testy

Kontrola statyczna:
```bash
python3 scripts/test-rg40xxh-panels.py
make validate
```

Test sprawdza poprawność wygenerowanych tabel firmware, wymiary i timing
640×480, zgodność `compatible` w obu DTS, ścieżkę instalacji firmware,
wybór panelu w generatorze obrazów oraz obecność obu wariantów U-Boot.

Sama kontrola statyczna nie potwierdza jeszcze, że ekran działa na fizycznej
konsoli. Po kompilacji należy sprawdzić oba warianty panelu na urządzeniu,
a także HDMI, jasność, dźwięk, uśpienie i wybudzanie. Obrazów nie należy
flashować przed identyfikacją DRAM i panelu.

## Licencja i pochodzenie

Generator i opisy pochodzą z PaperPlaneOS, projektu oznaczonego licencją
GPL-3.0-only. Oryginalne opisy zachowują wskazania ROCKNIX jako źródła
rejestrów i timingów paneli. Szczegóły pochodzenia znajdują się w polach
`sources` obu plików JSON.
