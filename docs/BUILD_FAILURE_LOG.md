# NEXUS OS — dziennik awarii kompilacji

## 2026-12-28 — GitHub Actions run 52291054792 / job 161724414264

Przebieg: https://github.com/solaris156/nexus-os/actions/runs/52291054792/job/161724414264  
Gałąź: `test/paperplane-rg40xxh-integration`  
Commit testowany przez CI: `4cb3fc4ec05bc405b10703250fcadd4bfc100ae1`  
Etap: `Extract Linux and stage built-in LCD firmware`  
Wynik: exit code 2.

### Objawy i dokładna przyczyna

Buildroot poprawnie pobrał i rozpakował źródła. Wcześniejsze testy integracyjne zakończyły się powodzeniem. Błąd wystąpił podczas nakładania patcha:

`008-0126-20241018_macroalpha82_rg35xx_add_additional_hardware_support.patch`

Log wykazał:
- hunk 2 nie pasował w `sun50i-h700-anbernic-rg35xx-2024.dts`;
- hunki 1 i 2 nie pasowały w `sun50i-h700-anbernic-rg35xx-h.dts`;
- hunk MMC2 w pliku bazowym został zastosowany.

Pierwsza rozbieżność wynikała z kolejności zmian. Patch NEXUS `0002-rg35xx-enable-HDMI-LCD.patch` dodaje do głównego DTS regulator LCD i węzeł SPI panelu. Oryginalny patch Batocera zakładał starszy układ pliku, w którym po regulatorze USB-C następował od razu koniec sekcji root. Hunk dodający regulator MMC2 został przeniesiony na stabilny punkt końcowy sekcji root, przed `&codec`. Zmiana MMC0/MMC2 została zachowana.

Druga rozbieżność wynikała z nieaktualnego fragmentu USB host w patchu z 2024 r. Źródła Linux 7.3.5 mają już nowszą definicję sprzętu USB host w pliku `sun50i-h700-anbernic-rg35xx-h.dts`, z regulatorami `reg_vcc3v8_usb` i `reg_vcc5v0_usb`. NEXUS RG40XX H buduje własny DTS oparty bezpośrednio na `rg35xx-plus.dts`, więc nie dziedziczy konfiguracji z pliku RG35XX-H. Zamiast nakładać przestarzały fragment patcha, konfigurację USB host przeniesiono bezpośrednio do DTS RG40XX H.

### Wprowadzone poprawki

1. Zachowano obsługę drugiego slotu microSD przez MMC2 i regulator 3,3 V na PE4.
2. Dostosowano punkt wstawienia regulatora MMC2 do aktualnego DTS po integracji panelu LCD.
3. Usunięto z patcha 008 stary, konfliktujący fragment dla `rg35xx-h.dts`.
4. Dodano do DTS RG40XX H konfigurację USB host: EHCI1, OHCI1, regulator 3,8 V sterowany PE5, regulator VBUS 5 V sterowany PI7 i powiązanie z USB PHY.
5. Usunięto wpis RGB LED przypisany do PI7, ponieważ ten sam pin steruje zasilaniem VBUS portu USB host. Nie wolno deklarować obu funkcji na jednym GPIO.
6. Zaktualizowano manifest pochodzenia komponentów i ten dziennik.

### Źródła

- Batocera, oryginalny patch MMC2/USB host: commit `9d095092efac5fcda7478e77b3becdba81a01006`.
- Linux stable 7.3.5, referencyjny DTS RG35XX-H: https://github.com/gregkh/linux/blob/v7.3.5/arch/arm64/boot/dts/allwinner/sun50i-h700-anbernic-rg35xx-h.dts
- Linux stable 7.3.5, bazowy DTS RG35XX 2024: https://github.com/gregkh/linux/blob/v7.3.5/arch/arm64/boot/dts/allwinner/sun50i-h700-anbernic-rg35xx-2024.dts

### Status po zmianach

- [x] Przyczyna awarii odczytana z pełnego logu joba.
- [x] Konflikt kontekstu patcha MMC2 poprawiony.
- [x] Konfiguracja USB host przeniesiona do właściwego DTS RG40XX H.
- [x] Konflikt GPIO PI7 (LED/VBUS) usunięty.
- [x] Manifest źródeł zaktualizowany.
- [x] Nowy build CI z poprawionym patchem i oryginalnym źródłem Batocera 1:1 — run `52297359804`, HEAD `747964c8f0e76959f73e3554e6ef81ec9360d8b6`; testy wstępne zakończone sukcesem, krok `Extract Linux and stage built-in LCD firmware` nadal trwa w ostatnim odczycie. Wynik kompilacji kernela/rootfs/obrazu nie jest jeszcze znany.
- [ ] Test USB host, SD2, paneli i zasilania na fizycznej konsoli — nie wykonano.

Nie uznajemy tej poprawki za potwierdzoną kompilacją, dopóki nowy przebieg CI nie przejdzie etapu nakładania wszystkich patchy i dalszej kompilacji. Nie wykonano flashowania urządzenia.


## Dodatkowa kontrola 2026-12-28 — oryginał Batocera 1:1

Pełny patch Batocera 0126 (serie 1/4–4/4) został zachowany bez adaptacji w `external/board/anbernic/rg40xx-h/linux-patches/upstream-batocera-1to1/0126-20241018_macroalpha82_rg35xx_add_additional_hardware_support.patch`. Git blob SHA oryginału: `4afb09aa5ba79093e8b2229cabea3cb54a11242c`. Aktywny patch 008 jest osobną adaptacją NEXUS i nie należy nakładać oryginału archiwalnego równolegle.


## 2026-12-28 — GitHub Actions run 52297180089 / job 161734930850

Przebieg: https://github.com/solaris156/nexus-os/actions/runs/52297180089/job/161734930850  
Commit testowany przez CI: `6a94f9ba057e1e1bc6de3fa056cc20c6e39d0ff3`  
Etap: `Extract Linux and stage built-in LCD firmware`  
Wynik: exit code 2.

### Dokładna przyczyna

Patch `009-0127-enable-mmc1-for-RG35XX-2024.patch` zastosował pierwszą część do wspólnego DTS RG35XX 2024, ale nie dopasował drugiej części usuwającej właściwości MMC1 z `sun50i-h700-anbernic-rg35xx-plus.dts`:

```
Hunk #1 FAILED at 23.
1 out of 1 hunk FAILED
```

Błąd nie dotyczył pobierania firmware ani patcha LCD. Zatrzymanie nastąpiło podczas nakładania patchy kernela.

### Poprawka NEXUS

- Zachowano oryginalny patch 0127 bez zmian w `linux-patches/upstream-original/009-0127-enable-mmc1-for-RG35XX-2024.patch`.
- Aktywną adaptację ograniczono do włączenia MMC1 we wspólnym DTS RG35XX 2024.
- Nie usuwamy węzła `mmc-pwrseq` z DTS RG35XX Plus. Plik Plus dziedziczy konfigurację kontrolera z DTS wspólnego i dodaje własną sekwencję zasilania Wi-Fi RTL8821CS.
- Dzięki temu zachowana jest obsługa wspólnego kontrolera MMC1 oraz sekwencja zasilania Wi-Fi w wariancie Plus.

### Weryfikacja

- [x] Pełny log błędnego joba przeanalizowany.
- [x] Przyczyna wskazana w konkretnym patchu i pliku DTS.
- [x] Oryginalny patch 1:1 zachowany oddzielnie.
- [x] Aktywna adaptacja patcha zapisana na gałęzi `test/paperplane-rg40xxh-integration`.
- [ ] Ponowny build kernela i obrazu SD — nowy przebieg CI uruchomiony; wynik oczekuje.
- [ ] Test Wi-Fi/SDIO oraz MMC1 na fizycznym RG40XX H — nie wykonano.

Nowy commit z poprawką: `f1c1e418d7e337048517599dad7107d997e53078`. Build nie jest jeszcze uznany za udany. 


## 2026-12-28 — uproszczenie MMC1 przez użycie gotowej konfiguracji upstream

Po analizie źródłowego DTS Linux 7.3.5 potwierdzono, że `sun50i-h700-anbernic-rg35xx-plus.dts` już zawiera kompletną konfigurację MMC1 dla Wi-Fi RTL8821CS:
- `vmmc-supply = <&reg_cldo4>`
- `vqmmc-supply = <&reg_aldo4>`
- `mmc-pwrseq = <&wifi_pwrseq>`
- `bus-width = <4>`
- `non-removable`
- `status = "okay"`
- węzeł `sdio_wifi` z przerwaniem PG15.

NEXUS RG40XX H dziedziczy ten plik przez `#include "sun50i-h700-anbernic-rg35xx-plus.dts"`. Oznacza to, że patch Batocera 0127 nie jest potrzebny do uruchomienia MMC1/Wi-Fi na RG40XX H. Jego próba przeniesienia właściwości do wspólnego DTS RG35XX 2024 tworzyła konflikt podczas nakładania patcha.

### Decyzja

- Usunięto adaptację 009-0127 z aktywnego katalogu patchy.
- Oryginalny patch 0127 1:1 pozostaje zachowany w `upstream-original/` do celów porównawczych.
- Nie zmieniono oryginalnego DTS RG35XX Plus ani kompletnej konfiguracji Wi-Fi.
- NEXUS korzysta bezpośrednio z gotowego, upstreamowego rozwiązania obecnego w Linux 7.3.5, tak samo jak systemy bazujące na tym DTS.

### Weryfikacja

- [x] Potwierdzono zawartość bazowego DTS RG35XX Plus w Linux stable v7.3.5.
- [x] Potwierdzono, że RG40XX H dziedziczy ten DTS.
- [x] Wyłączono zbędny, konfliktujący patch z aktywnej serii.
- [x] Zachowano oryginał 1:1.
- [ ] Pełny build CI i obraz SD — oczekuje.
- [ ] Test Wi-Fi/SDIO na fizycznym RG40XX H — nie wykonano.

Źródło: `gregkh/linux`, tag `v7.3.5`, plik `arch/arm64/boot/dts/allwinner/sun50i-h700-anbernic-rg35xx-plus.dts`.


## 2026-12-28 — GitHub Actions run 52299032434 / job 161741124173

Przebieg: https://github.com/solaris156/nexus-os/actions/runs/52299032434  
Commit: `d135f7dc7d7370c6e4c100ffbf26d809bc6593fa`  
Etap: `Run RG40XX H panel integration checks`  
Wynik: exit code 1.

### Przyczyna

Po prawidłowym wyłączeniu patcha MMC1 z aktywnej serii liczba plików patchy spadła z 55 do 54, ale test nadal wymagał dokładnie 55. Test zatrzymał pipeline przed ekstrakcją kernela. Nie był to błąd patchowania kernela.

### Poprawki i kontrola kompletnego komponentu

1. Test liczby aktywnych patchy poprawiono do 54.
2. Oryginalny, kompletny patch Batocera 0127 zachowano bez zmian w `linux-patches/upstream-original/`; nie jest stosowany na Linux 7.3.5.
3. Powód: Linux stable 7.3.5 ma już pełny węzeł `&mmc1` w `sun50i-h700-anbernic-rg35xx-plus.dts`, wraz z regulatorami CLDO4/ALDO4, `mmc-pwrseq`, magistralą 4-bitową, `non-removable`, statusem `okay` i urządzeniem RTL8821CS z przerwaniem PG15. DTS RG40XX H dziedziczy ten plik.
4. Dodano `scripts/test-upstream-mmc1.py`, który po ekstrakcji źródeł Linux sprawdza cały odziedziczony węzeł MMC1/Wi-Fi, dziedziczenie bazowego DTS oraz to, że oryginalny patch pozostaje zachowany poza aktywną serią.
5. Workflow uruchamia ten test przed instalacją firmware LCD i przed konfiguracją/kompilacją kernela.
6. Manifest pochodzenia poprawiono, aby wskazywał rzeczywistą lokalizację oryginału i jego status.

### Status

- [x] Test wstępny paneli i integracji przeszedł na kolejnym przebiegu.
- [x] Testy SD2, CPU/GPU, Syncthing, A/B, platformy i pakietów Buildroot przeszły.
- [x] Konfiguracja Buildroot przeszła.
- [ ] Nowy test odziedziczonego MMC1 i etap ekstrakcji kernela — oczekuje na wynik CI dla najnowszego commita.
- [ ] Pełna kompilacja rootfs i obrazu SD — niepotwierdzona.
- [ ] Test fizycznego urządzenia — nie wykonano.

Nie uznajemy problemu za zakończony, dopóki najnowszy CI nie przejdzie etapu 13, zbuduje rootfs, utworzy obraz SD i przejdzie weryfikację artefaktów.
