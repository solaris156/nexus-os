# Środowisko deweloperskie NEXUS OS

## Host

Docelowe środowisko pracy projektu:
- Debian 13 x86_64.
- 8 GB RAM.
- 4 wątki CPU.
- Buildroot 2026.11.
- Kernel Linux 7.3.5 dla Allwinner H700.
- Repozytorium: `~/Projects/nexus-os`.
- Katalog roboczy Buildroot: `~/nexus-work`.

Buildroot powinien pracować na systemie plików Linux (najlepiej ext4). Nie umieszczaj aktywnego drzewa kompilacji na exFAT ani w katalogu współdzielonym z macOS/VM. Zachowaj wolne miejsce na źródła, cache pobrań, obiekty kompilacji i obrazy wynikowe.

## Wymagania hosta

Uruchom:
```sh
make validate
make host-check
```

Na Debianie 13 brakujące podstawowe narzędzia można doinstalować poleceniem:
```sh
sudo apt update
sudo apt install build-essential bc bison cpio file flex gawk git make patch perl python3 pkg-config rsync unzip wget curl xz-utils openssl
```

## Preflight konfiguracji Buildroot

Przed pierwszą kompilacją wykonaj:
```sh
make preflight
```

Preflight pobiera lub sprawdza przypięty Buildroot 2026.11, generuje konfigurację dla zewnętrznego drzewa NEXUS i sprawdza, czy wymagane pakiety oraz kernel są faktycznie włączone. Nie buduje kernela, rootfs ani obrazu karty SD.

## Pierwsza kompilacja

Na hoście z 8 GB RAM zacznij od dwóch zadań:
```sh
JOBS=2 make build-rootfs
```

Kompilacja buduje kernel, root filesystem, warianty U-Boot oraz eksperymentalne obrazy SD. Katalog roboczy można zmienić przez `NEXUS_WORKDIR`, a liczbę równoległych zadań przez `JOBS`.

## Ważne ograniczenia sprzętowe

- Nie zapisuj obrazu na oryginalnej karcie Anbernic podczas pierwszej weryfikacji.
- Wariant LPDDR3/LPDDR4 musi odpowiadać rzeczywistej pamięci urządzenia.
- Panel V1/V2 musi być dobrany do faktycznej rewizji ekranu. Plik `nexus-boot.conf` na partycji boot pozwala wybrać `h700_model=rg40xx-h` albo `h700_model=rg40xx-h-v2-panel`.
- Samo utworzenie obrazu nie potwierdza działania ekranu, dźwięku, Wi-Fi, kontrolerów, baterii ani suspend/resume.
- Nie flashuj obrazu, dopóki nie zostanie potwierdzony wariant DRAM i panelu oraz sprawdzona zawartość obrazu.

## Status

NEXUS OS pozostaje projektem eksperymentalnym. Udany preflight potwierdza konfigurację Buildroot, a udany build potwierdza kompilowalność. Dopiero test na fizycznym RG40XX H potwierdzi zgodność sprzętową.
