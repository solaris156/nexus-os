# NEXUS OS — plan integracji sprawdzonych komponentów

## Cel

Rozwijamy istniejący NEXUS OS dla Anbernic RG40XX H (Allwinner H700), a nie rozpoczynamy nowego projektu. Zachowujemy własne pakiety, konfiguracje, dokumentację i dotychczasowe prace. Z innych systemów przenosimy źródła, receptury, konfiguracje i skrypty, po czym dostosowujemy je do układu katalogów, Buildroota i interfejsu NEXUS.

## Zasady integracji

1. Nie kopiujemy gotowego obrazu ani nieznanych binariów z innych dystrybucji.
2. Preferujemy kod źródłowy, receptury Buildroot, konfiguracje, skrypty i poprawki z przypiętym commitem.
3. Każdy import musi mieć wskazane repozytorium, commit, ścieżkę, licencję i zakres zmian NEXUS.
4. Nie łączymy modułów kernela, DTB, U-Boota ani firmware z różnych wersji kernela/ABI.
5. Komponent jest oznaczony jako gotowy dopiero po kompilacji dla AArch64 i teście na RG40XX H. Samo dodanie do defconfig nie oznacza działania.
6. BIOS-y, ROM-y i komercyjne zasoby gier nie są dystrybuowane razem z systemem. NEXUS może zapewnić katalogi, import, kontrolę sum i informację o brakujących plikach.

## Co zachowujemy z NEXUS

- Buildroot External i konfigurację RG40XX H.
- Obecną strukturę pakietów NEXUS oraz launcher i App Manager.
- RetroArch oraz rdzenie Gambatte, FCEUmm i mGBA.
- PPSSPP jako emulator standalone.
- Pakiety Syncthing, File Browser, aria2, yt-dlp i rclone.
- PortMaster jako integrację wymagającą zgodnych runtime'ów.
- Polską lokalizację, dokumentację, układ partycji i mechanizmy danych użytkownika.
- Dotychczasowe konfiguracje H700, DTS, U-Boota i testy kernela jako materiał źródłowy do weryfikacji, nie jako potwierdzenie gotowego obrazu.

## Źródła i zakres adaptacji

### ARMIGA — główne źródło rozwiązań dla RG40XX H

Repozytorium: https://github.com/amigagamesplus/armiga

Do adaptacji:
- konfiguracja sprzętu H700 i RG40XX H;
- DTS-y dla standardowego panelu oraz wariantu V2;
- konfiguracja kernela, obsługa Wi-Fi RTL8821CS i Bluetooth;
- skrypty startowe CPU/GPU, ZRAM, dźwięku, sieci i przycisków;
- konfiguracja SDL3/KMSDRM oraz Mesa/Panfrost;
- mechanizmy aktualizacji, diagnostyki i układu danych;
- launcher jako wzorzec zachowania i obsługi kontrolera, nie jako obowiązkowa podmiana launchera NEXUS.

Ważne: ARMIGA w aktualnej konfiguracji Buildroot wyłącza budowanie kernela i korzysta z przygotowanych binariów. NEXUS nie będzie bezwarunkowo kopiował tych binariów ani modułów. W pierwszej kolejności adaptujemy źródła, DTS, konfiguracje i skrypty. Kernel i moduły NEXUS muszą pochodzić z jednego, spójnego procesu budowania.

### Batocera — źródło integracji H700 i emulacji

Repozytorium: https://github.com/batocera-linux/batocera.linux

Do adaptacji:
- poprawki H700 i ich kolejność;
- ustawienia urządzeń wejściowych i kontrolerów;
- poprawki RetroArch i konfiguracja KMSDRM;
- receptury emulatorów i bibliotek, jeżeli są zgodne z wersją Buildroot NEXUS;
- skrypty systemowe po sprawdzeniu zależności.

Każdy zestaw poprawek kernela musi być przypięty do konkretnego commita i sprawdzony z wybraną wersją Linux. Nie pobieramy automatycznie całej serii patchy do innego drzewa kernela.

### ROCKNIX — źródło rozwiązań mainline

Repozytorium: https://github.com/ROCKNIX/distribution

Do adaptacji:
- rozwiązania dla mainline Linux na urządzeniach H700;
- obsługa joypada, wejścia i mapowania przycisków;
- konfiguracja DRM/KMS, audio i zarządzania energią;
- poprawki urządzeń, które można niezależnie zweryfikować w NEXUS.

### KNULLI, muOS i dArkOS — wzorce funkcjonalne

Wykorzystujemy ich rozwiązania jako odniesienie dla:
- organizacji biblioteki gier;
- konfiguracji emulatorów;
- skrótów kontrolera;
- zarządzania zapisami, stanami i kartą SD;
- prostego menu ustawień i aktualizacji.

Nie przenosimy binariów ani skryptów bez ustalenia ich źródła, licencji, zależności i zgodności z H700.

## Docelowa architektura NEXUS

- System bazowy: Buildroot, BusyBox, AArch64, glibc.
- Sprzęt: jeden spójny kernel, DTB, U-Boot i zestaw modułów dla rozpoznanego wariantu RG40XX H.
- Grafika: DRM/KMS, Mesa/Panfrost, GBM/EGL i SDL2/SDL3 zależnie od wymagań konkretnej aplikacji.
- Interfejs: NEXUS Launcher jako główne menu; RetroArch i emulatory uruchamiane jako aplikacje.
- Gry: RetroArch i rdzenie, PPSSPP oraz osobno kwalifikowane emulatory i PortMaster.
- Dane: osobna partycja użytkownika na ROM-y, BIOS-y, zapisy, konfiguracje i metadane.
- Usługi: SSH, synchronizacja i serwer plików uruchamiane na żądanie, niepotrzebne usługi wyłączone domyślnie.
- Aktualizacje: weryfikacja sum, zachowanie danych użytkownika i możliwość odzyskania systemu.

## Kryteria zakończenia

NEXUS nie jest uznawany za gotowy po samej konfiguracji. Wymagane są:

1. poprawna konfiguracja Buildroot;
2. pełna kompilacja kernela, rootfs i bootloadera;
3. utworzenie obrazu bez kasowania istniejących katalogów roboczych;
4. kontrola sum i struktury partycji;
5. identyfikacja wariantu DRAM i panelu urządzenia;
6. test startu, ekranu, sterowania, dźwięku, Wi-Fi, Bluetooth, baterii i uśpienia/wybudzania;
7. test uruchomienia emulatorów i zapisów;
8. test aktualizacji oraz odzyskiwania;
9. raport z wersjami, commitami źródeł i wynikami testów.

## Pierwszeństwo prac

1. Ustabilizować jedną ścieżkę bootowania RG40XX H.
2. Zintegrować sprawdzony stos H700 z zachowaniem źródeł NEXUS.
3. Doprowadzić do powtarzalnej kompilacji obrazu.
4. Uruchomić podstawowy launcher i RetroArch.
5. Dodać i przetestować emulatory oraz PortMaster.
6. Dodać usługi opcjonalne, aktualizator i narzędzia administracyjne.
7. Przygotować wydanie testowe i instrukcję odzyskiwania.

## Licencje i pochodzenie

Przed włączeniem każdego importowanego komponentu należy zachować jego licencję, informacje o autorach i wymagane pliki NOTICE/COPYING. Licencja repozytorium nadrzędnego nie zastępuje licencji poszczególnych pakietów, firmware i zasobów.
