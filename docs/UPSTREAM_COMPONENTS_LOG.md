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


## Wpis 002 — Batocera H700: aktywna seria patchy kernela

- Status: `INTEGRATED` — katalog jest wskazany przez `BR2_LINUX_KERNEL_PATCH` w konfiguracji RG40XX H; pełny build 7.3.5 jest w trakcie.
- Projekt: https://github.com/batocera-linux/batocera.linux
- Commit źródłowy: `9d095092efac5fcda7478e77b3becdba81a01006`
- Oryginalna ścieżka: `board/batocera/allwinner/h700/linux_patches/`
- Kopia w NEXUS: `external/board/anbernic/rg40xx-h/linux-patches/upstream/`
- Zakres: 50 patchy Batocera z zachowanymi nagłówkami i kolejnością NEXUS; dotyczą m.in. GPU OPP, PWM/backlight, MIPI LCD, MMC, joypada, HDMI audio, USB OTG, zegarów, baterii i suspend.
- Integralność: pliki aktywnej serii porównano po Git blob SHA z przypiętym drzewem źródłowym; pełna lista ścieżek i SHA znajduje się w `docs/UPSTREAM_COMPONENTS_MANIFEST.md`.
- Licencja: zachowano oryginalne nagłówki; przed dystrybucją należy zweryfikować warunki poszczególnych patchy i zachować wymagane notices.
- Build: patchset jest w ścieżce kompilacji Linux 7.3.5; na moment wpisu ekstrakcja/re-konfiguracja kernela trwa. Nie oznaczono jako `BUILD-PASSED` ani `DEVICE-TESTED`.

## Wpis 003 — PaperPlaneOS: poprawki H700 i sterownik single-ADC

- Status: `INTEGRATED` — pięć patchy znajduje się w aktywnym katalogu serii kernela; pełny build 7.3.5 jest w trakcie.
- Projekt: https://github.com/PaperPlaneOS/paperplane
- Commit źródłowy: `0ea4e485c7ed91df84a8af4f9077f150ef0f0199`
- Oryginalna ścieżka: `chips/h700/kernel/patches/`
- Kopia w NEXUS: `external/board/anbernic/rg40xx-h/linux-patches/upstream/`
- Zakres: sterownik ROCKNIX single-ADC i kalibracja analogów oraz poprawki timingów panelu, orientacji RGB i MMC power-sequence.
- Integralność: pięć aktywnych plików porównano po Git blob SHA; manifest zawiera źródłowe ścieżki i SHA.
- Licencja: zachowano oryginalne nagłówki i autorstwo; przed dystrybucją wymagany przegląd licencji poszczególnych plików.
- Build: nie oznaczono jako `BUILD-PASSED` ani `DEVICE-TESTED`.

## Wpis 004 — PaperPlaneOS: archiwum dodatkowych kandydatów H700

- Status: `IMPORTED-1TO1` — kopie zachowane w archiwum, nieaktywne w konfiguracji kernela.
- Projekt: https://github.com/PaperPlaneOS/paperplane
- Commit źródłowy: `0ea4e485c7ed91df84a8af4f9077f150ef0f0199`
- Oryginalna ścieżka: `chips/h700/kernel/patches/`
- Kopia w NEXUS: `external/board/anbernic/rg40xx-h/linux-patches/paperplane-candidates/`
- Zakres: 13 kandydatów dotyczących kontrolera TCON, kodeka audio, MMC, HDMI, I2C i GPIO keys.
- Integralność: kopie porównano po Git blob SHA; pełny wykaz jest w manifeście.
- Powód braku aktywacji: część zmian ma zależności sprzętowe lub może dublować aktywne poprawki. Włączanie nastąpi dopiero po wykazaniu potrzeby i testach na Linux 7.3.5.
- Nie oznaczono jako `INTEGRATED`, `BUILD-PASSED` ani `DEVICE-TESTED`.


## Wpis 005 — U-Boot H700, DRAM, panel i A/B boot

- Status: `INTEGRATED` — źródła są częścią pakietu `nexus-uboot-h700`; kompilacja U-Boot/TF-A w bieżącym CI nie została jeszcze potwierdzona.
- Źródła: Batocera `9d095092efac5fcda7478e77b3becdba81a01006` oraz PaperPlane `0ea4e485c7ed91df84a8af4f9077f150ef0f0199`.
- Dokładne kopie: cztery patche U-Boot z Batocera, trzy patche loadera z PaperPlane, dwa defconfigi LPDDR3/LPDDR4 z PaperPlane i overlay DTS DDR3 z Batocera.
- Kopie NEXUS: `external/package/nexus-uboot-h700/`.
- Integralność: wszystkie 10 plików porównano po Git blob SHA; zestawienie znajduje się w `docs/UPSTREAM_COMPONENTS_MANIFEST.md`.
- Adaptacje NEXUS: receptura Buildroot, skrypt startowy, fragment konfiguracji, integracja TF-A i obsługa uniwersalnego SPL. Nie są kopiami 1:1.
- Ważna rozbieżność: receptura NEXUS obecnie wskazuje U-Boot `2026.01`, podczas gdy przypięta receptura Batocera używa `2026.04`. Patch `0004-suspend-stub-build-against-u-boot-2026.04.patch` pochodzi z zestawu 2026.04. Weryfikujemy, czy aktualny wariant NEXUS buduje się poprawnie; w razie błędu należy wyrównać wersję U-Boot do 2026.04 zamiast omijać patch.
- Licencje: U-Boot GPL-2.0+, TF-A BSD-3-Clause; licencje i notices patchy zachować zgodnie z oryginalnymi repozytoriami.
- Nie oznaczono jako `BUILD-PASSED` ani `DEVICE-TESTED`.


## Wpis 006 — HDMI/LCD mixer patch: dostosowanie do Linux 7.3.5

- Status: `INTEGRATED` — poprawka jest aktywnym pierwszym patchem w defconfig; ponowny CI ma jeszcze potwierdzić jej aplikację.
- Źródło: ROCKNIX `74962532e9c9a92e47e7fa1d27a01b6d2ec5bd3e`; identyczny upstream blob występuje również w Batocera `9d095092efac5fcda7478e77b3becdba81a01006`.
- Oryginalna ścieżka ROCKNIX: `projects/ROCKNIX/devices/H700/patches/linux/0002-rg35xx-enable-HDMI-LCD.patch`.
- Git blob SHA źródła: `a90cf21ed6d4878f348d61b73e78da49b8ab6637`.
- Aktywny plik NEXUS: `external/board/anbernic/rg40xx-h/linux-patches/0002-rg35xx-enable-HDMI-LCD.patch`.
- Poprzedni blob NEXUS: `cac6434551837a05c1a8483d908b7733f2785e89`; nowy blob po adaptacji: `556a87b7281c6639b5f4ef559f8d7123b6a600e5`.
- Przyczyna: CI dla Linux 7.3.5 odrzucił hunk 14, ponieważ upstreamowy kontekst oczekiwał `of_property_present(...)`, którego nie ma w źródle `sun8i_mixer.c` z Linux 7.3.5.
- Zmiana: wyłącznie kontekst hunku 14 dopasowano do rzeczywistego kodu 7.3.5 (komentarz rozpoczynający blok DMA). Nie zmieniono logiki usuwającej przypisanie `sun8i_engine_ops`. Oryginalny import 1:1 pozostaje nietknięty w `upstream-batocera-1to1/`.
- Poprzedni test: GitHub Actions run `52282973022`, job `161687676461`; zatrzymany na hunku 14. Nie oznaczono jako `BUILD-PASSED` ani `DEVICE-TESTED`.

## Dalsze wpisy

Każdy następny komponent z Batocera, ROCKNIX, KNULLI, PaperPlane lub innego projektu otrzymuje kolejny numer i pełne pochodzenie. Nie modyfikować kopii w katalogu `upstream-*-1to1`; zmiany NEXUS przechowywać oddzielnie.
