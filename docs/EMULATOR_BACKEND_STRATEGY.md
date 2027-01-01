# Strategia backendów emulacji NEXUS

## Cel

Przygotować NEXUS tak, aby uruchamianie gier nie było uzależnione od RetroArch. RetroArch pozostaje jednym z backendów, ale launcher i katalog gier mają korzystać ze wspólnego kontraktu uruchamiania. Dzięki temu można dodawać emulatory standalone bez przebudowy interfejsu i bez zmiany struktury biblioteki ROM.

To jest specyfikacja integracyjna. Nie oznacza, że wymienione emulatory zostały już zbudowane lub przetestowane na RG40XX H.

## Docelowy podział

- NEXUS Launcher: biblioteka, okładki, filtry, ostatnio uruchamiane gry.
- NEXUS Emulator Manager: wybór backendu, argumenty uruchomienia, środowisko, logi i obsługa błędów.
- Backend adapters: osobny adapter dla RetroArch i każdego emulatora standalone.
- System services: DRM/KMS, EGL/GLES, ALSA, input, montowanie /userdata.
- User data: ROM-y, BIOS-y, konfiguracje, zapisy i stany gier na /userdata.

Launcher nie powinien znać szczegółów CLI konkretnego emulatora. Odczytuje manifest systemu i wywołuje emulator przez adapter.

## Kontrakt adaptera

Każdy backend powinien deklarować:
- stabilny identyfikator i nazwę;
- obsługiwane platformy/systemy;
- ścieżkę programu oraz wersję;
- format argumentów i wymagane zmienne środowiskowe;
- wymagane BIOS-y i katalogi danych;
- obsługę zapisów, stanów, screenshotów i trybu pełnoekranowego;
- backend graficzny i audio;
- limity pamięci oraz znane ograniczenia sprzętowe;
- licencję i źródło przypięte do konkretnej wersji/commita.

Proponowany manifest JSON:

```json
{
  "schema_version": 1,
  "id": "mgba",
  "kind": "standalone",
  "systems": ["gba"],
  "executable": "/usr/bin/mgba",
  "args": ["--fullscreen", "{rom}"],
  "working_directory": "/userdata",
  "save_directory": "/userdata/saves/gba",
  "bios_directory": "/userdata/bios",
  "graphics": ["sdl2", "gles"],
  "status": "candidate"
}
```

Pola specyficzne dla emulatora muszą być walidowane. Nie wolno wykonywać manifestów pobranych z niezaufanych źródeł jako skryptów powłoki. Ścieżki ROM i katalogów danych muszą być przekazywane jako osobne argumenty, bez składania polecenia przez shell.

## Priorytety dla RG40XX H / H700

| Priorytet | System | Kandydat standalone | Uwagi |
|---|---|---|---|
| P0 | Game Boy / Game Boy Color | Gambatte | Najpierw porównać standalone z istniejącym rdzeniem Libretro; nie dublować bez korzyści. |
| P0 | Game Boy Advance | mGBA | Sprawdzić SDL, audio, input i stabilność zapisów. |
| P0 | NES | FCEUX | Ocenić koszt zależności i wydajność względem FCEUmm. |
| P1 | SNES | Snes9x | Preferować lekką konfigurację ARM64; sprawdzić licencję i renderer. |
| P1 | Mega Drive | Genesis Plus GX standalone lub adapter Libretro | Wybrać wariant o najniższym koszcie utrzymania. |
| P1 | PlayStation | DuckStation | Eksperyment; nie obiecywać płynnej pracy bez pomiarów. |
| P1 | Dreamcast | Flycast | Kandydat; wymaga audytu GLES/Panfrost i pamięci. |
| P1 | Arcade | MAME | Ograniczony zestaw, nie pełny ciężki build. |
| P2 | DOS | DOSBox Staging | Test sterowania, audio i mapowania klawiatury. |
| P2 | PSP | PPSSPP | Już istnieje jako standalone; wykorzystać jako pierwszy przykład adaptera. |
| poza zakresem | GameCube/Wii, PS2 | Dolphin, PCSX2 | Nie traktować jako realnego celu wydajnościowego H700. |

## Zasady wyboru

1. Nie przenosić automatycznie każdego rdzenia Libretro do osobnego procesu. Wybierać standalone tam, gdzie daje lepszą integrację, stabilność, funkcje lub wydajność.
2. Nie utrzymywać dwóch implementacji tego samego emulatora bez uzasadnienia.
3. RetroArch pozostaje opcjonalnym backendem i może obsługiwać systemy, dla których standalone jest słabszy lub trudniejszy w utrzymaniu.
4. Wszystkie wersje muszą być przypięte; używać wyłącznie stabilnych wydań, zgodnie z polityką NEXUS.
5. Nie dodawać ROM-ów, BIOS-ów ani komercyjnych danych gier do obrazu.
6. Statusy muszą rozróżniać: skatalogowany, recepta Buildroot, zbudowany, uruchomiony na urządzeniu, przetestowany funkcjonalnie.

## Plan wdrożenia

### Etap 1 — kontrakt i test harness
- Dodać walidator manifestów.
- Dodać bezpieczny launcher procesu bez użycia shella.
- Obsłużyć kody wyjścia, sygnały, timeout, logi i przywrócenie ekranu/audio po zakończeniu emulatora.
- Dodać testy jednostkowe dla argumentów, ścieżek, brakujących ROM-ów i BIOS-ów.

### Etap 2 — pierwszy adapter
- Podłączyć istniejący PPSSPP jako pierwszy backend standalone.
- Przenieść konfigurację ROM, zapisów i logowania do manifestu.
- Sprawdzić powrót do launchera oraz zachowanie po awarii emulatora.

### Etap 3 — porównanie 8/16-bit
- Zmierzyć istniejące Gambatte, mGBA i FCEUmm.
- Zbudować tylko te standalone, które przejdą audyt zależności i licencji.
- Porównać płynność, opóźnienie wejścia, zużycie RAM, CPU, temperaturę i baterię.

### Etap 4 — rozszerzenie platform
- Przygotować recepty dla Snes9x, Flycast, MAME i DOSBox Staging.
- DuckStation pozostawić jako eksperyment do czasu potwierdzenia renderera i wydajności.
- Dodać automatyczne testy startu oraz raport zgodności do macierzy oprogramowania.

## Kryteria akceptacji

Backend nie może otrzymać statusu supported, dopóki:
- kompilacja ARM64 przechodzi w czystym Buildroot;
- zależności są zamknięte i przypięte;
- start i zamknięcie działają na RG40XX H;
- działają przyciski, audio i renderer;
- zapis gry jest tworzony w /userdata i pozostaje po restarcie;
- brak BIOS-u lub błędny ROM daje czytelny komunikat;
- test dłuższej sesji nie ujawnia wycieków pamięci ani zawieszeń;
- licencja i dystrybucja pakietu są zaakceptowane.

## Decyzja architektoniczna

NEXUS powinien być niezależny od RetroArch na poziomie launchera i menedżera emulatorów, ale nie powinien usuwać RetroArch z systemu na tym etapie. Migracja ma następować stopniowo, backend po backendzie, po pomiarach na rzeczywistym urządzeniu.
