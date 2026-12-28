# Libretro core catalog import

Imported the pinned core inventory from the project-owned
solaris156/rg40xxh-os repository at source commit
275d4f47055dbaf9b6eb7db4987818f11a76f1e7.

The inventory contains 40 core entries. Three already have NEXUS
Buildroot recipes: FCEUmm, Gambatte and mGBA. The remaining entries are
catalogued candidates only; they are not automatically enabled or built.

The adapted validator/exporter reads cores.tsv and produces
configs/libretro-core-candidates.json. It checks IDs, repository names, pinned
tags/commits, build methods and required metadata. It deliberately does not
generate or overwrite Buildroot recipes. Each candidate needs an individual
license, dependency, H700 compatibility, memory-use and build audit first.

The source repository declares its own scripts and recipes GPL-2.0-or-later.
That does not change the license of any upstream libretro core. Before adding
a core to a distributable image, record its actual upstream license and run
Buildroot legal-info.
