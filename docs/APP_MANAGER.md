# NEXUS App Manager

NEXUS App Manager 0.1.1 zawiera menedżer paczek NEXUS, interfejs SDL2 oraz adapter PortMaster.

## Integracja PortMaster

NEXUS deleguje katalog, kontrolę zgodności, pobieranie, instalowanie, odinstalowywanie i runtime'y do oficjalnego backendu HarbourMaster z https://github.com/PortsMaster/PortMaster-GUI. Nie implementuje ponownie protokołów PortMaster V1/V3 i nie traktuje archiwów ZIP PortMaster jako paczek NEXUS.

Zainstaluj oficjalny pakiet PortMaster według https://www.portmastergames.com/installation do /userdata/system/PortMaster. Adapter szuka HarbourMaster również w typowych alternatywnych lokalizacjach. Ścieżkę można ustawić zmienną NEXUS_HARBOURMASTER=/pełna/ścieżka/harbourmaster.

Polecenia:
- nexus-ports status
- nexus-ports refresh
- nexus-ports list
- nexus-ports runtimes
- nexus-ports install 2048
- nexus-ports remove 2048
- nexus-ports runtime-install mono-6.12.0.122-aarch64.squashfs

Adapter używa tablic argumentów zamiast powłoki i waliduje nazwy portów. P / Y w interfejsie przełącza katalog NEXUS i PortMaster. A / Enter instaluje port, L / START sprawdza i instaluje runtime wymagany przez zaznaczony port, R / X odświeża katalog, B / Esc wraca.

PortMaster musi być zainstalowany osobno. NEXUS nie pobiera ani nie podmienia po cichu kodu upstream. Archiwa runtime'ów mogą być bardzo duże; instaluj tylko wymagane. Niektóre porty wymagają plików gry dostarczonych przez użytkownika. Sama obecność portu w katalogu nie gwarantuje wydajności na RG40XX H. Porty zawierają skrypty i pliki wykonywalne, więc instalacja oznacza zaufanie do ich autorów. NEXUS nie zapewnia jeszcze sandboxa dla portów.

Indeksy NEXUS i PortMaster pozostają oddzielne. Paczki .nexus obsługuje nexus-apps, a ZIP-y PortMaster wyłącznie HarbourMaster.
