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


---

## Rozszerzony audyt PaperPlane, ROCKNIX, Batocera, KNULLI i muOS

Ta część uzupełnia wcześniejszy plan o konkretne rozwiązania sprzętowe i
funkcje, które sprawdziliśmy dla RG40XX H. Zachowujemy dotychczasowe
odniesienia do ARMIGA i innych projektów; poniższa lista opisuje dodatkowe
źródła oraz aktualny stan prac.

### PaperPlane OS

Źródło: https://github.com/PaperPlaneOS/paperplane

Przeniesione lub przygotowane na gałęzi testowej:
- dwa zestawy danych inicjalizacji LCD (oryginalny i V2);
- generator firmware panelu i osadzanie plików w kernelu przed kompilacją;
- konfiguracja drugiego kontrolera microSD;
- wzorzec OPP GPU, z limitem do 648 MHz zgodnym z tabelą Batocera;
- aliasy katalogów ROM dla układów PaperPlane, ROCKNIX/KNULLI i muOS.

W NEXUS zaadaptowano już:
- odczyt PE6 i automatyczny wybór panelu w U-Boot;
- rozpoznawanie LPDDR3/LPDDR4 w SPL;
- wznowienie ostatniej gry i przełączanie zawartości przez menu RetroArch/NCI.

Do dalszego portu pozostają pomiar i optymalizacja czasu startu oraz
opcjonalna integracja Tailscale. Game Switcher NEXUS korzysta z historii
RetroArch i polecenia LOAD_CONTENT; nie jest kopią pełnoekranowego
przełącznika PaperPlane.

### ROCKNIX

Źródło: https://github.com/ROCKNIX/distribution

Wykorzystujemy:
- mainline Linux i Panfrost jako kierunek dla grafiki H700;
- sterownik single-ADC joypad i poprawki kalibracji analogów;
- konfigurację drugiego slotu microSD;
- ustawienia kontrolerów Bluetooth i zachowanie LED jako referencję.

ROCKNIX dokumentuje także CPU 1,5 GHz jako opcję overclockingu. NEXUS nie
włącza tego domyślnie. Priorytetem są stabilność, temperatura i czas pracy
na baterii. ROCKNIX opisuje swój tryb suspend jako fake suspend, więc nie
traktujemy go jako potwierdzenia deep sleep.

### Batocera

Źródło: https://github.com/batocera-linux/batocera.linux

W NEXUS wykorzystujemy przypięte poprawki H700 dla DRM/DE33, panelu MIPI,
PWM/backlight, HDMI audio, joypada, baterii, MMC, zegarów i obsługi
zasilania. Patchset jest weryfikowany względem Linux 7.3.5. Tabela GPU
kończy się na 648 MHz; wyższy krok 696 MHz z KNULLI nie jest włączony.

Warto jeszcze przenieść po testach:
- testy deep suspend/resume na fizycznej konsoli;
- aktualizację U-Boot jako osobną, kontrolowaną operację;
- obsługę RTC oraz pełniejsze informacje o baterii;
- pozostałe poprawki oszczędzania energii.

### KNULLI

Źródło: https://github.com/knulli-cfw/knulli-linux

KNULLI pozostaje cennym źródłem zachowania interfejsu i funkcji użytkowych:
- Battery HUD;
- GPU Boost, który dobiera wydajność GPU do obciążenia CPU;
- skanowanie Syncthing po zamknięciu gry;
- ustawienia kontrolerów, LED i urządzeń audio.

W NEXUS istnieje już wskaźnik baterii i odwracalny profil CPU/GPU:
CPU przechodzi na `schedutil`, a GPU na `simple_ondemand` podczas gry,
po czym wracają wcześniejsze wartości. Bluetooth audio jest skonfigurowane
przez BlueZ/PipeWire, ale wymaga sprawdzenia na urządzeniu. Pełny dynamiczny
boost i fizyczne zachowanie synchronizacji wymagają osobnych testów. Skan
Syncthing po wyjściu z gry działa jako opcjonalna funkcja.

KNULLI dla RG40XX H opisuje kernel Allwinner BSP 4.9.170. Nie mieszamy go
z mainline 7.3.5 NEXUS.

### muOS

Źródło: https://community.muos.dev/t/how-to-add-more-content/297

muOS pozwala na własne nazwy podkatalogów w folderze `roms` na SD1 lub
SD2. NEXUS rozpoznaje typowe nazwy folderów, a dodatkowe aliasy można
dopisać w `/userdata/system/sd2-folders.conf`. Karta SD2 jest montowana
tylko do odczytu; import nie zmienia oryginalnej struktury ani zapisów.

### Status implementacji na gałęzi testowej

- LCD: firmware obu wariantów, PE6 detection i cztery DTB łączące panel z typem DRAM.
- DRAM: jeden uniwersalny SPL wykrywa LPDDR3/LPDDR4 przed treningiem pamięci.
- SD2: wykrywanie partycji z ROM-ami, montowanie read-only i skanowanie
  katalogów; nie wyjmować karty podczas pracy urządzenia.
- GPU: OPP do 648 MHz oraz profil `simple_ondemand`; wymaga pomiarów.
- CPU: profil `schedutil` na czas gry; bez podkręcania.
- Bateria: wskaźnik procentowy w launcherze z odświeżaniem co około minutę.
- Syncthing: opcjonalny skan po wyjściu z gry jest już dostępny; pełne
  zarządzanie synchronizacją pozostaje do kolejnych etapów; resume, Game
  Switcher, deep suspend i Bluetooth audio mają już implementację testową.
  Pełne RGB nie jest opisane w aktualnym Device Tree RG40XX H.

Testy hosta i CI nie zastępują testu fizycznej konsoli. Przed uznaniem
funkcji za wspieraną trzeba sprawdzić oba panele, oba typy DRAM, kontrolery,
HDMI audio, Wi-Fi/Bluetooth, temperaturę, baterię i wielokrotne
usypianie/wybudzanie.


### Syncthing po zakończeniu gry — wdrożenie opt-in

Wzorzec skanowania po wyjściu z gry z PaperPlane/KNULLI jest teraz
dostępny w NEXUS przez wrapper `nexus-syncthing`. Pakiet pozostaje
opcjonalny i nie jest uruchamiany automatycznie. Po ręcznym uruchomieniu
usługi użytkownik może włączyć skanowanie folderów po zamknięciu emulatora.
Wywołanie używa lokalnego REST API Syncthing z kluczem z jego własnego
`config.xml`. Gdy usługa nie działa lub opcja jest wyłączona, launcher
niczego nie uruchamia i nie zmienia konfiguracji synchronizacji.


### Bootloader, aktualizacje i diagnostyka startu

W PaperPlane warto dodatkowo wykorzystać zestaw poprawek U-Boot:
- pomiar etapów startu od SPL do kernela (bootstage marks);
- cichszy start bez zbędnych komunikatów;
- ograniczenie kopiowania obrazu kernela;
- wykrywanie LPDDR3/LPDDR4 po strapach i dobór właściwego treningu DRAM;
- odczyt rewizji panelu z PE6;
- mechanizm `ppslot` z wyborem partycji systemowej, próbą aktualizacji i powrotem do poprzedniego slotu.

Mechanizm ppslot został zaadaptowany wraz z układem A/B NEXUS:
p1 BOOT, p2 SYSTEM-A, p3 USERDATA, p4 SYSTEM-B. Aktualizator zapisuje
wyłącznie nieaktywny rootfs, sprawdza sumę i odczyt zwrotny, a następnie
ustawia próbny slot. U-Boot wraca do poprzedniego slotu po nieudanych
startach. U-Boot i partycja BOOT nadal nie są aktualizowane automatycznie.

NEXUS już buduje oddzielne stuby suspend dla LPDDR3 i LPDDR4 w TF-A.
Warto przenieść z PaperPlane bootstage marks, bo pozwolą mierzyć czas
poszczególnych etapów i wskazać, czy opóźnienie powstaje w SPL, U-Boot,
kernelu czy usługach userspace.


### Bateria i ładowanie H700

W vendored patchset Batocera znajdują się również poprawki AXP717:
- poprawne zgłaszanie stanu pełnego na zakończenie ładowania;
- ustawienie prądu końcowego 128 mA zgodnie z firmware producenta;
- załadowanie modelu fuel-gauge producenta;
- maksymalny prąd ładowania 1,5 A zgodnie z wartością opisaną jako vendor current.

Ponieważ RG40XX H dziedziczy bazowy Device Tree RG35XX 2024, te zmiany
obejmują także nasz wariant sprzętowy. Nie zwiększamy tych wartości
samodzielnie. Po pierwszym obrazie trzeba sprawdzić temperaturę PMIC,
temperaturę baterii, prąd ładowania i wskazanie 100% na fizycznym urządzeniu.


### RetroArch i lokalny interfejs sterowania

29 poprawek RetroArch z przypiętego commitu Batocera są przechowywane
lokalnie w repozytorium. NEXUS włącza sieciowy interfejs poleceń RetroArch
potrzebny do SAVE_STATE/LOAD_CONTENT, ale lokalna poprawka ogranicza
nasłuch UDP wyłącznie do 127.0.0.1. Nie udostępniamy sterowania RetroArch
innym urządzeniom w sieci.
