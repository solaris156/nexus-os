# Menedżer aplikacji NEXUS

Menedżer aplikacji NEXUS 0.1.1 składa się z narzędzia wiersza poleceń, interfejsu graficznego SDL2 oraz integracji z oryginalnym interfejsem PortMaster.

## Oryginalny pakiet PortMaster

Podczas budowania systemu NEXUS pobiera przypięte, oficjalne wydanie PortMaster GUI:
- Projekt źródłowy: https://github.com/PortsMaster/PortMaster-GUI
- Wydanie: 2026.12.16-1557
- Plik: PortMaster.zip
- Suma SHA-256 jest sprawdzana przez Buildroot.

Pakiet zawiera interfejs Pugwash, HarbourMaster, biblioteki Pythona, skrypty i narzędzia. NEXUS nie zastępuje go własną kopią programu.

Przy pierwszym uruchomieniu, po zamontowaniu partycji /userdata, skrypt S03nexus-portmaster kopiuje pliki do /userdata/system/PortMaster. Dane programu pozostają na partycji użytkownika. Istniejąca instalacja nie jest automatycznie nadpisywana.

## Menedżer pakietów NEXUS

Menedżer:
- odczytuje indeksy pakietów NEXUS dostępne przez HTTPS;
- pozwala dodawać i usuwać indeksy, odświeżać je oraz wyszukiwać pakiety;
- sprawdza sumę SHA-256 archiwum i sumy wszystkich plików;
- odrzuca niebezpieczne ścieżki, dowiązania i niedozwolone typy plików;
- instaluje aplikacje wyłącznie w /userdata/apps/<identyfikator>.

Oficjalny indeks NEXUS pozostaje pusty do czasu przygotowania i przetestowania pakietów dla RG40XX H.

## Polecenia PortMaster

- nexus-ports status
- nexus-ports gui
- nexus-ports refresh
- nexus-ports list (katalog JSON HarbourMaster przekształcony do formatu interfejsu)
- nexus-ports runtimes
- nexus-ports install 2048
- nexus-ports remove 2048
- nexus-ports runtime-install <nazwa-środowiska>

## Polecenia menedżera aplikacji

- nexus-apps repo list
- nexus-apps repo add <id> <nazwa> <adres-indeksu-https>
- nexus-apps repo refresh
- nexus-apps search <fraza>
- nexus-apps install <id>
- nexus-apps list
- nexus-apps run <id>
- nexus-apps remove-app <id>

## Interfejs graficzny

Operacje odświeżania katalogów i instalacji są wykonywane w tle, aby nie blokować rysowania ekranu. Przełączanie między katalogiem NEXUS i PortMaster:
- klawiatura: **T**;
- kontroler: **L1**.

W katalogu PortMaster można instalować porty i potrzebne im środowiska uruchomieniowe. Oryginalny interfejs Pugwash uruchamia **P** lub **Y**. Przed jego uruchomieniem NEXUS zwalnia SDL/KMS, a po zamknięciu odtwarza własne okno.

## Środowiska uruchomieniowe i miejsce na dane

Do systemu dołączany jest standardowy pakiet PortMaster.zip, a nie duży instalator zawierający wszystkie środowiska. Potrzebne środowiska są pobierane na żądanie i zapisywane na partycji danych. Dzięki temu podstawowy system nie zajmuje niepotrzebnie setek megabajtów.

Niektóre porty wymagają plików danych gry dostarczanych przez użytkownika. NEXUS nie dołącza komercyjnych zasobów gier ani plików BIOS.

## Aktualizacje i bezpieczeństwo

Wersję pakietu i sumę SHA-256 należy aktualizować razem w recepturze Buildroot. Istniejące dane użytkownika nie są nadpisywane podczas startu systemu. Potrzebny jest osobny mechanizm aktualizacji z kopią zapasową ustawień, motywów i środowisk.

Pakiety PortMaster mogą zawierać wykonywalne skrypty. Instalacja oznacza zaufanie do ich autora i źródła. NEXUS nie uruchamia portów w odizolowanym środowisku. Przed instalacją należy sprawdzić wymagania i zgodność z urządzeniem.
