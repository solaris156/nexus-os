# Grafika i RetroArch — profil RG40XX H

## Decyzja architektoniczna

NEXUS OS dla RG40XX H używa własnego, spójnego stosu mainline:

- Linux 7.3.5, AArch64, Allwinner H700;
- DRM/KMS przez sterowniki sun4i i kontrolery wyświetlania H700;
- Mesa/Panfrost dla Mali-G31;
- GBM/EGL i OpenGL ES;
- RetroArch: `video_driver = "gl"`, `video_context_driver = "kms"`;
- launcher NEXUS: SDL2 bez X11 i Wayland.

Konfiguracja kernela zawiera m.in. `CONFIG_DRM=y`, `CONFIG_DRM_PANFROST=y`,
`CONFIG_DRM_SUN4I=y`, `CONFIG_DRM_SUN6I_DSI=y` i obsługę HDMI. To jest
docelowa ścieżka dla obrazu NEXUS, a nie stary stos BSP z kernela 4.9.170.

## Czego uczymy się od innych systemów

| Projekt | Stos na RG40XX H | Co wykorzystujemy |
|---|---|---|
| ROCKNIX | Mainline Linux, Panfrost, Sway | Główny wzorzec architektury graficznej |
| Batocera | Rozwiązania H700, DRM/KMS | Poprawki panelu, HDMI i mechanikę wyboru złącza po adaptacji |
| KNULLI | Allwinner BSP 4.9.170, Mali G31 | Zgodność z wariantami sprzętu i zachowanie na starszym BSP |
| muOS | BSP Allwinner, framebuffer i narzędzia wyświetlacza | Wykrywanie `/dev/fb0`, `/dev/disp`, rozdzielczości i HDMI |

Nie wolno mieszać kernela BSP, modułów Mali, bibliotek userspace i DTB z mainline.
Sam fakt, że urządzenie ma H700 i Mali-G31, nie oznacza zgodności binariów ani
sterowników między tymi stosami.

## Ważne rozróżnienie: /dev/dri i framebuffer

Na starym stosie BSP urządzenie może udostępniać `/dev/fb0` i `/dev/disp`
bez węzła `/dev/dri/card0`. Dokumentacja muOS opisuje te interfejsy jako
osobne elementy konfiguracji. W analizie muOS dla RG35XX H/RG40XX H
odnotowano framebuffer 640x480 i brak `/dev/dri`; jest to obserwacja
konkretnej wersji muOS, a nie uniwersalna reguła dla każdego firmware.

NEXUS mainline oczekuje DRM/KMS. Nie należy przełączać RetroArch na
framebuffer tylko dlatego, że diagnostyka wykonana na Stock OS lub muOS
pokazuje `/dev/fb0`. To inne środowisko uruchomieniowe.

## Wybór złącza DRM

Poprawka NEXUS w `007-006-drm-conn.patch` jest ograniczona do wspólnego
modułu DRM RetroArch używanego przez KMS. Nie modyfikuje już nieużywanych
w tym profilu backendów libgo2, OGA ani alternatywnego drm_gfx.

Opcjonalny plik `/var/run/drmConn` zawiera indeks złącza w kolejności
zwróconej przez `drmModeGetResources()` dla karty DRM wybranej przez
RetroArch. Przed zastosowaniem indeksu kod sprawdza zakres, stan CONNECTED
i obecność trybów. Gdy pliku brakuje, jest niepoprawny albo wskazuje
nieaktywne złącze, RetroArch zachowuje automatyczny wybór upstream.

Indeks jest lokalny dla konkretnej karty DRM i kolejności enumeracji.
Nie jest trwałym identyfikatorem złącza i nie należy kopiować go w ciemno
między różnymi kernelami lub urządzeniami. Domyślnie NEXUS nie tworzy tego
pliku — automatyczny wybór pozostaje domyślny.

## Wybór rozdzielczości

Upstreamowy algorytm RetroArch pozostaje domyślny: wybiera tryb pasujący
do żądanej rozdzielczości i częstotliwości, a w razie potrzeby korzysta
z trybu domyślnego. Opcjonalny `/var/run/drmMode` może wskazać indeks trybu
z listy wybranego złącza. Indeks jest akceptowany tylko w zakresie
`0 .. count_modes-1`.

Nie wolno wykonywać `drmModeSetCrtc()` w `drm_get_encoder()` przed
utworzeniem GBM surface i uzyskaniem bufora scanout. Właściwy modeset
wykonuje później ścieżka KMS RetroArch, po przygotowaniu bufora.
Dlatego wcześniejsza poprawka wykonująca modeset w `drm_get_encoder()`
została wycofana z aktywnego zestawu i zachowana w `deferred/`.

## Dlaczego nie aktywujemy patcha libgo2

NEXUS uruchamia RetroArch przez GL + KMS. Dodatkowy wybór rozdzielczości
w zależności libgo2 dotyczy innego backendu i nie jest potrzebny dla tej
konfiguracji. Patch pozostaje w katalogu `deferred/` wraz z opisem
pochodzenia; nie jest nakładany podczas budowania RetroArch.

## Diagnostyka na urządzeniu

Po uruchomieniu NEXUS należy wykonać:

```sh
nexus-retroarch-graphics-info
```

Skrypt jest tylko do odczytu. Raportuje kernel, model urządzenia, węzły
`/dev/dri`, framebuffer, sterowniki DRM, złącza i tryby widoczne w sysfs
oraz ustawienia RetroArch. Nie zmienia rozdzielczości i nie wykonuje
modesetu.

Dla NEXUS mainline oczekujemy w szczególności:

- `/dev/dri/card0`;
- sterownika DRM sun4i dla kontrolera wyświetlania;
- renderera Mali obsługiwanego przez Panfrost/Mesa;
- złącza panelu wewnętrznego w stanie `connected` z trybem 640x480;
- po podłączeniu HDMI — dodatkowego złącza i listy trybów HDMI.

Obecność `/dev/fb0` nie jest błędem: DRM fbdev emulation może udostępniać
framebuffer równolegle. Nie jest on jednak backendem RetroArch w profilu KMS.

## Kryteria akceptacji

1. Patch preflight przechodzi na czystym źródle RetroArch v1.22.2.
2. Buildroot kompiluje RetroArch z KMS, EGL i GLES bez X11/Wayland.
3. Na fizycznym RG40XX H RetroArch uruchamia menu i grę na ekranie 640x480.
4. Brak plików `drmConn` i `drmMode` nie blokuje startu.
5. Błędny lub nieaktywny indeks powoduje powrót do automatycznego wyboru.
6. HDMI działa po podłączeniu i odłączeniu bez utraty obrazu na panelu.
7. Testowane są przełączanie trybów, wyjście z gry i ponowne przejęcie DRM przez launcher.
8. Nie oznaczamy grafiki jako DEVICE-TESTED przed sprawdzeniem na fizycznym urządzeniu.

## Źródła

- ROCKNIX RG40XX H: https://rocknix.org/devices/anbernic/rg40xx-h/
- KNULLI RG40XX H: https://knulli.org/devices/anbernic/rg40xx-h/
- muOS Device Configuration: https://muos.dev/docs/technical/device
- KNULLI release notes: https://knulli.org/
- RetroArch v1.22.2 KMS source: https://github.com/libretro/RetroArch/tree/v1.22.2/gfx/drivers_context
