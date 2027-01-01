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
- Zakres: 48 patchy Batocera 1:1 oraz dwie adaptacje NEXUS oparta na patchu Batocera; 5 patchy PaperPlane jest aktywnych osobno. Zestaw dotyczy m.in. GPU OPP, PWM/backlight, MIPI LCD, MMC, joypada, HDMI audio, USB OTG, zegarów, baterii i suspend.
- Integralność: 53 z 55 aktywnych patchy są dokładnymi kopiami po Git blob SHA; dwa patche (PWM i MIPI) są adaptacjami NEXUS, a oryginał 1:1 zachowano w `upstream-batocera-1to1/`. Pełna lista ścieżek i SHA znajduje się w `docs/UPSTREAM_COMPONENTS_MANIFEST.md`.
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
- Wersja bazowa NEXUS `2026.01` jest zgodna z przypiętym pakietem loadera PaperPlane. Batocera w tym commicie używa `2026.04`; patch `0004-suspend-stub-build-against-u-boot-2026.04.patch` pochodzi z ich nowszego zestawu. Weryfikujemy jego zgodność z U-Boot 2026.01; nie należy automatycznie podnosić wersji, ponieważ pozostałe patche i defconfigi loadera NEXUS są oparte na PaperPlane 2026.01.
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


## Wpis 007 — RetroArch: 29 poprawek Batocera dla KMSDRM i kontrolerów

- Status: `INTEGRATED` — wszystkie 29 patchy są w katalogu wskazanym przez recepturę RetroArch; build AArch64 jest jeszcze niepotwierdzony.
- Projekt: https://github.com/batocera-linux/batocera.linux
- Commit źródłowy: `9d095092efac5fcda7478e77b3becdba81a01006`
- Oryginalna ścieżka: `package/batocera/emulators/retroarch/retroarch/`
- Kopia NEXUS: `external/package/nexus-retroarch/upstream/`
- Zakres: 29 patchy dla wejścia, mapowania przycisków, DRM/KMS, rozdzielczości, konfiguracji i zachowania interfejsu.
- Integralność: 29/29 Git blob SHA zgodne; pełna lista jest w `docs/UPSTREAM_COMPONENTS_MANIFEST.md`.
- Sam RetroArch jest pobierany z przypiętego commita `4b74434a30c534c763b60ba4cc16f6a94a611c5f`, licencja GPL-3.0+.
- Lokalna poprawka NEXUS ogranicza UDP command interface do localhost; nie jest częścią upstream Batocera.
- Nie oznaczono jako `BUILD-PASSED` ani `DEVICE-TESTED`.

## Wpis 008 — Emulatory i PortMaster: przypięte źródła pakietów

- Status: `INTEGRATED` — poniższe pakiety są włączone w defconfig; kompilacja i uruchomienie na RG40XX H pozostają do potwierdzenia.
- RetroArch: `libretro/RetroArch`, commit `4b74434a30c534c763b60ba4cc16f6a94a611c5f`, GPL-3.0+.
- Gambatte: `libretro/gambatte-libretro`, commit `c0d68b5558324305da54bd5d1a31af66c4b0bf5a`, GPL-2.0+.
- FCEUmm: `libretro/libretro-fceumm`, commit `fb919fb6fa881aaa6279b765d480220579e5c606`, GPL-2.0+.
- mGBA: `mgba-emu/mgba`, commit `d77f1f6be967d6b13d4a2798f0a24196194bbc29`, MPL-2.0.
- PPSSPP: `hrydgard/ppsspp`, commit `facf1f401c5fe1cf56c66463352c80ec1f2f7419`, GPL-2.0+.
- PortMaster: oficjalny pakiet `PortsMaster/PortMaster-GUI`, release `2026.12.16-1557`, MIT; SHA-256 `08020f6bbe77421d87f32093d5672993c5f5e4f7a24fa9d9ce80b3b883d8c4cf`.
- BIOS-y, ROM-y i komercyjne zasoby gier nie są dołączane do obrazu.
- Nie oznaczono jako `BUILD-PASSED` ani `DEVICE-TESTED`.


## Wpis 009 — PWM backlight: adaptacja kolejności patchy DTS

- Status: `INTEGRATED` — adaptacja jest w aktywnej serii; kolejny CI musi potwierdzić jej aplikację.
- Projekt: Batocera Linux, commit `9d095092efac5fcda7478e77b3becdba81a01006`.
- Oryginalna ścieżka: `board/batocera/allwinner/h700/linux_patches/0010-rg35xx-enable-pwm-backlight.patch`.
- Git blob SHA oryginału: `f235dfe764345c32c6e9e3101d20382c4babb7de`.
- Oryginał 1:1 zachowano w `external/board/anbernic/rg40xx-h/linux-patches/upstream-batocera-1to1/0010-rg35xx-enable-pwm-backlight.patch`.
- Aktywny plik adaptowany: `external/board/anbernic/rg40xx-h/linux-patches/upstream/003-0010-rg35xx-enable-pwm-backlight.patch`.
- Nowy Git blob SHA adaptacji: `476cd03b7393d7b7f69ddba1e6b1d4e6991ff55c` (po korekcie nagłówka hunku).
- Przyczyna: wcześniejszy patch HDMI/LCD dodaje do DTS bloki `&tcon_lcd0` i `&tcon_lcd0_out_lcd` po `&usbphy`. Oryginalny patch PWM zakładał, że `&usbphy` jest końcem pliku, więc jego trzeci hunk nie pasował.
- Zmiana: dwa pierwsze hunki PWM pozostają bez zmian. Trzeci hunk został zakotwiczony w bloku `&tcon_lcd0_out_lcd`, po którym dodawany jest `&pwm { status = "okay"; };`. Nie zmieniono logiki sterowania podświetleniem.
- Poprzedni test: run `52285153145`, job `161695497745`; patch HDMI przeszedł, patch PWM zakończył się na hunku 3. Zlib 1.4 pobrany z głównego serwera zwrócił HTML zamiast archiwum, ale Buildroot poprawnie pobrał właściwy plik z `sources.buildroot.net`; nie był to błąd blokujący.
- Dodatkowa korekta po CI runie `52286980613`: patch parser wykazał `malformed patch at line 58: 2.47.1`, ponieważ nagłówek trzeciego hunku liczył wiersz function-context jako część hunku. Poprawiono liczniki na `@@ -466,2 +472,6 @@`; nie zmieniono treści dodawanego bloku PWM.
- Nie oznaczono jako `BUILD-PASSED` ani `DEVICE-TESTED`.


## Wpis 011 — Uniwersalny sterownik panelu MIPI: import poprawionej wersji Batocera

- Status: `INTEGRATED` — aktywny patch został zastąpiony nowszą, niezmodyfikowaną wersją Batocera; zastosowanie w Linux 7.3.5 i kompilacja wymagają potwierdzenia przez CI.
- Projekt: https://github.com/batocera-linux/batocera.linux
- Commit źródłowy nowej wersji: `0692a5b1d1e8db1fb5f1f759e9a295c75ada0732`.
- Oryginalna ścieżka: `board/batocera/allwinner/h700/linux_patches/0110-v2_20250226_kikuchan98_drm_panel_add_generic_mipi_panel_driver.patch`.
- Git blob SHA nowej wersji: `f659e5ab2cb2b68251b18f11b39bffa03c46d9cd`.
- Aktywny plik NEXUS: `external/board/anbernic/rg40xx-h/linux-patches/upstream/005-0110-v2_20250226_kikuchan98_drm_panel_add_generic_mipi_panel_driver.patch`.
- Poprzedni import Batocera 1:1 z commita `9d095092efac5fcda7478e77b3becdba81a01006` pozostaje nietknięty w `upstream-batocera-1to1/0110-v2_20250226_kikuchan98_drm_panel_add_generic_mipi_panel_driver.patch`, blob SHA `a76533697f1d3d70b8e21e5e2d34b02a0c23cacf`.
- Przyczyna wymiany: poprzednia aktywna wersja odrzucała hunk Kconfig w CI runie `52288650060`, job `161706410361`. W Linux 7.3.5 między wpisami Mantix i NEC znajduje się wpis Motorola. Nowsza wersja Batocera kotwiczy zmianę przy istniejącym wpisie `DRM_PANEL_MOTOROLA_MOT` i następującym po nim `DRM_PANEL_NEC_NL8048HL11`, zgodnie z kolejnością w źródle Linux 7.3.5.
- Zakres importu: zastąpiono aktywny plik kompletną wersją patcha z Batocera 1:1. Nie zmieniano ręcznie kodu sterownika, schematu DT ani logiki obsługi panelu.
- Weryfikacja: porównano Kconfig hunk z dokładnym plikiem `drivers/gpu/drm/panel/Kconfig` z Linux v7.3.5; kotwice Motorola i NEC występują w tej kolejności. Pełne zastosowanie wszystkich pozostałych hunków musi potwierdzić CI.
- Nie oznaczono jako `BUILD-PASSED` ani `DEVICE-TESTED`.

## Dalsze wpisy

Każdy następny komponent z Batocera, ROCKNIX, KNULLI, PaperPlane lub innego projektu otrzymuje kolejny numer i pełne pochodzenie. Nie modyfikować kopii w katalogu `upstream-*-1to1`; zmiany NEXUS przechowywać oddzielnie.


## Wpis 010 — ROCKNIX H700: oryginalne DTS Anbernic RG40XX H

- Status: `IMPORTED-1TO1` — oryginalne pliki zachowane jako referencja upstream; aktywne DTS NEXUS nie zostały nadpisane.
- Projekt: https://github.com/ROCKNIX/distribution
- Commit źródłowy: `74962532e9c9a92e47e7fa1d27a01b6d2ec5bd3e`
- Oryginalny plik bazowy: `projects/ROCKNIX/devices/H700/linux/dts/allwinner/sun50i-h700-anbernic-rg40xx-h.dts`
- Git blob SHA pliku bazowego: `a34b784ac37f2c1d37540d114740d6cf52d53fbd`
- Oryginalny plik panelu V2: `projects/ROCKNIX/devices/H700/linux/dts/allwinner/sun50i-h700-anbernic-rg40xx-h-v2-panel.dts`
- Git blob SHA pliku panelu V2: `36c87d48eed20596939abcb37b6173fdca39055e`
- Kopie 1:1 w NEXUS:
  - `external/board/anbernic/rg40xx-h/dts/upstream-rocknix-1to1/sun50i-h700-anbernic-rg40xx-h.dts`
  - `external/board/anbernic/rg40xx-h/dts/upstream-rocknix-1to1/sun50i-h700-anbernic-rg40xx-h-v2-panel.dts`
- Licencja z nagłówków źródłowych: `GPL-2.0-only OR BSD-2-Clause`; zachowano oryginalne nagłówki i informację o autorze.
- Cel: zachować sprawdzoną konfigurację RG40XX H dla joypada, UART5, RGB LED i wariantów panelu jako dokładny punkt odniesienia do aktywnych DTS NEXUS.
- Integracja: nie podmieniono aktywnych plików, ponieważ zawierają dodatkowe ustawienia NEXUS (m.in. parametry wejścia analogowego, aliasy, Bluetooth i HDMI). Kopie ROCKNIX pozostają nieaktywne i nie są jeszcze częścią builda.
- Build: brak testu kompilacji dla tego archiwalnego importu; nie oznaczono jako `INTEGRATED`, `BUILD-PASSED` ani `DEVICE-TESTED`.

## Wpis 007 — Audyt i zawężenie grafiki RetroArch dla H700 mainline

- Status: `INTEGRATED` — dokumentacja profilu graficznego, diagnostyka tylko do odczytu i zawężone poprawki znajdują się w gałęzi testowej; brak jeszcze potwierdzenia pełnego builda i testu urządzenia.
- Cel: dopasować RetroArch v1.22.2 do faktycznego stosu NEXUS: Linux mainline 7.3.5, DRM/KMS, Mesa/Panfrost, GBM/EGL i GLES.
- Analiza porównawcza: ROCKNIX jest wzorcem mainline/Panfrost; KNULLI i muOS dokumentują starszy Allwinner BSP 4.9.170/Mali oraz interfejsy framebuffer/disp; Batocera pozostaje źródłem historycznej logiki wyboru złącza DRM.
- Zmiana NEXUS: aktywny `007-006-drm-conn.patch` został ograniczony do `gfx/common/drm_common.c`, czyli wspólnej ścieżki DRM/KMS. Wybór złącza jest walidowany pod kątem zakresu, stanu CONNECTED i dostępnych trybów; niepoprawny wybór wraca do automatycznego wykrywania.
- Zmiana NEXUS: wcześniejszy patch libgo2 przeniesiono do `deferred/`, ponieważ nie należy do wybranego backendu GL/KMS. Patch wykonujący `drmModeSetCrtc()` podczas `drm_get_encoder()` wycofano z aktywnego stosu; właściwy modeset następuje dopiero po utworzeniu GBM scanout buffer.
- Zmiana NEXUS: aktywny patch rozdzielczości zachowuje upstreamowy algorytm doboru trybu i dodaje jedynie opcjonalny, walidowany indeks z `/var/run/drmMode`.
- Diagnostyka: `nexus-retroarch-graphics-info` raportuje urządzenia DRM, framebuffer, sterowniki, złącza i tryby. Skrypt nie zmienia konfiguracji ani stanu ekranu.
- Dokumentacja: `docs/RETROARCH_GRAPHICS.md` oraz odnośnik w `docs/HARDWARE_STACK.md`.
- Test: oczekuje się przejścia preflight wszystkich 27 aktywnych patchy na czystym źródle RetroArch v1.22.2. Kompilacja AArch64 i test na fizycznym RG40XX H pozostają wymagane; wpis nie ma statusu `BUILD-PASSED` ani `DEVICE-TESTED`.
