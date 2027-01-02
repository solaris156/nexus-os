# Oryginalne poprawki Batocera — kopie 1:1

Ten katalog przechowuje oryginalne pliki patchy Batocera bez adaptacji NEXUS.
Nie jest wskazany przez `BR2_LINUX_KERNEL_PATCH` i nie jest nakładany podczas
budowania. Dzięki temu oryginał pozostaje porównywalny z aktywną adaptacją.

## Patch 0126 — MMC2 i USB host

- Repozytorium: https://github.com/batocera-linux/batocera.linux
- Commit: `9d095092efac5fcda7478e77b3becdba81a01006`
- Ścieżka źródłowa: `board/batocera/allwinner/h700/linux_patches/0126-20241018_macroalpha82_rg35xx_add_additional_hardware_support.patch`
- Lokalna kopia: `0126-20241018_macroalpha82_rg35xx_add_additional_hardware_support.patch`
- Git blob SHA: `4afb09aa5ba79093e8b2229cabea3cb54a11242c`

Aktywna adaptacja dla NEXUS znajduje się w katalogu
`../upstream/008-0126-20241018_macroalpha82_rg35xx_add_additional_hardware_support.patch`.
Adaptacja zachowuje obsługę MMC2, natomiast część USB host dla RG35XX-H
zastąpiono konfiguracją w DTS RG40XX H. Nie nakładać oryginału 1:1 i adaptacji
jednocześnie — dotyczą częściowo tych samych zasobów sprzętowych.

Przed oznaczeniem patcha jako zgodnego wymagane jest przejście CI z Linux 7.3.5.
