# RetroArch NEXUS — audit bazowy

Data audytu: 2027-01-01  
Gałąź: `feature/retroarch-nexus-enhancements`  
Repozytorium: `solaris156/nexus-os`  
Commit bazowy: `1f42ee256a1af5cc5f05b3b1d3dc7450d0850a3f`

## Zakres i ograniczenia

Audyt wykonano na podstawie plików śledzonych w repozytorium i konfiguracji pakietu. Nie jest to jeszcze test kompilacji: bez uruchomienia Buildroot z pobranym źródłem RetroArch nie można potwierdzić, że każdy patch nakłada się czysto ani że wynikowy program działa na H700.

## Ustalenia

### Źródło i konfiguracja

- Źródło RetroArch jest przypięte do commita `4b74434a30c534c763b60ba4cc16f6a94a611c5f`.
- Pakiet buduje wariant KMS/DRM + EGL/OpenGL ES, bez X11, Wayland i Vulkan.
- Własne `NEXUS_RETROARCH_TARGET_CFLAGS` dodaje `-DEGL_NO_X11` i katalog nagłówków staging do CFLAGS. Komentarz w makefile wyjaśnia, że test `check_header()` w qb używa CFLAGS.
- Hash archiwum źródłowego jest przypięty w `nexus-retroarch.hash`.
- Konfiguracja domyślna używa ALSA, udev, polskiego języka oraz ścieżek danych w `/userdata`.

### Inwentaryzacja patchy

W katalogu pakietu znajdują się:
- 26 patchy vendored z przypiętego Batocera commit `9d095092efac5fcda7478e77b3becdba81a01006`;
- 1 lokalny patch NEXUS `030-nci-bind-loopback.patch`, ograniczający interfejs UDP Network Command do `127.0.0.1`.

Łącznie: **27 plików patchy obecnych w katalogu**.

Ważna rozbieżność: `upstream/README.md` opisuje 29 patchy i wymienia pliki `008-007-drm-libgo-resolution.patch`, `009-008-drm-resolution.patch` oraz `015-014-input_sort_devices.patch`, których nie ma w katalogu pakietu. W związku z tym dokumentacja nie odpowiada faktycznej zawartości repozytorium. Należy ją poprawić, a brakujących patchy nie przywracać bez sprawdzenia ich pochodzenia i kompatybilności.

Patch `004-003-coreinfos.patch` **jest obecny** w katalogu głównym pakietu. Buildroot automatycznie aplikuje pasujące pliki `*.patch` z katalogu pakietu, więc na podstawie aktualnego makefile nie ma podstaw, by uznać go za wyłączony. Wcześniejsza informacja o jego wyłączeniu wymaga weryfikacji względem logu konkretnego builda.

### Ryzyka do sprawdzenia

1. **Patch 003 — wykrywanie pkg-config.** Zmienia wybór narzędzia w `qb/qb.comp.sh` z `pkgconf` lub `pkg-config` na samo `pkg-config`. Trzeba potwierdzić, że host-pkgconf zapewnia tę nazwę w środowisku Buildroot i że skrypt zachowuje poprawną obsługę braku programu.
2. **Patch 002 — plik X11.** Modyfikuje `gfx/common/x11_common.c`, mimo że konfiguracja wyłącza X11. Należy ustalić, czy patch jest nadal potrzebny w przypiętym źródle i czy nie maskuje problemu konfiguracji.
3. **Patch 012 — RGA.** Zmienia nagłówek Rockchip na `rga/drmrga.h` w sterowniku OGA. To wymaga potwierdzenia dostępności właściwego nagłówka i tego, czy ścieżka OGA jest w ogóle używana w docelowej konfiguracji H700.
4. **Patch 030 — Network Command.** Ograniczenie do loopback jest właściwą ochroną dla lokalnego Game Switcher. Należy zachować tę poprawkę i przetestować, że procesy lokalne nadal mogą się łączyć, a ruch z sieci nie.
5. **Konfiguracja instalacji.** Warto sprawdzić, czy katalogi filtrów i pliki `.so`/`.filt`/`.dsp` istnieją dla wszystkich wariantów kompilacji; obecne polecenia `cp` mogą zakończyć instalację błędem, jeśli glob nie dopasuje plików.
6. **Sterownik wideo.** Konfiguracja pliku wskazuje `video_driver = "gl"` i `video_context_driver = "kms"`, natomiast pakiet kompiluje EGL/OpenGL ES. Należy potwierdzić rzeczywiste wartości wykryte przez configure oraz start na urządzeniu, zamiast zakładać, że sama obecność flag oznacza działający tor DRM/EGL.

## Plan walidacji

1. Uzgodnić manifest z faktyczną listą patchy i sprawdzić wszystkie nagłówki diffów względem przypiętego źródła.
2. Wykonać próbę aplikacji całej serii patchy na czystym archiwum RetroArch, z logiem dla każdego patcha.
3. Uruchomić konfigurację Buildroot i zachować pełne `config.log`, wynik testu EGL oraz wygenerowane flagi.
4. Skompilować pakiet i sprawdzić instalację plików binarnych, filtrów, konfiguracji i coreinfo.
5. Na RG40XX H przetestować DRM/KMS, EGL/GLES, dźwięk ALSA, kontrolery udev, RGA (jeżeli aktywne), zapis/odczyt stanów oraz lokalne NCI.
6. Dopiero po pozytywnych testach sprzętowych zatwierdzić optymalizacje wydajności.

## Status po audycie

- [x] Potwierdzono przypięcie źródła i hash.
- [x] Zebrano faktyczną listę patchy z katalogu pakietu.
- [x] Wykryto rozbieżność manifestu: 29 deklarowanych vs 26 obecnych patchy upstream.
- [x] Potwierdzono obecność lokalnego patcha NCI.
- [ ] Nie potwierdzono jeszcze czystego nakładania wszystkich patchy.
- [ ] Nie potwierdzono kompilacji ani działania na RG40XX H.
