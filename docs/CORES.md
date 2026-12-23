# Libretro cores included in NEXUS OS

NEXUS currently builds these cores:

| System | Core | Installed library | License |
|---|---|---|---|
| Game Boy / Game Boy Color | Gambatte | gambatte_libretro.so | GPL-2.0+ |
| Nintendo Entertainment System | FCEUmm | fceumm_libretro.so | GPL-2.0+ |

The source repositories are pinned to immutable commits in their package
makefiles:
- Gambatte: libretro/gambatte-libretro, c0d68b5558324305da54bd5d1a31af66c4b0bf5a
- FCEUmm: libretro/libretro-fceumm, fb919fb6fa881aaa6279b765d480220579e5c606

ROM directories:
- /userdata/roms/gb
- /userdata/roms/nes

Optional Game Boy BIOS files belong in /userdata/bios. NEXUS does not ship
ROMs, BIOS files or copyrighted game content. Users must provide files they
are legally entitled to use.

Other cores are not enabled until their upstream source, license, build
requirements and RG40XX H performance are reviewed. In particular, some
popular cores have non-commercial or other restrictive licenses and will
not be included by default.
