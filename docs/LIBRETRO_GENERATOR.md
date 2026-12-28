# Libretro generator import

The original `scripts/gen-libretro-cores.py` from the user's
`solaris156/rg40xxh-os` repository is retained in
`scripts/reference/rg40xxh-gen-libretro-cores.py` for provenance and reuse.

It was written for the source repository's `package/` tree and
`BR2_EXTERNAL_RG40XXH_PATH`; running it unmodified inside NEXUS would write
outside the NEXUS external tree and generate package names that do not match
the existing `nexus-libretro-*` recipes. It is therefore not run by CI.

NEXUS keeps the 40 pinned core definitions in
`external/package/nexus-libretro-cores/cores.tsv`. The safe checker
`scripts/check-libretro-catalog.py` validates the table, unique names,
pinned revisions, build methods, and consistency of recipes already imported.
It never rewrites files or updates upstream revisions.

Six core recipes are integrated and individually built by the component
workflow: FCEUmm, Gambatte, mGBA, Nestopia, QuickNES and Fuse. Other rows are
an inventory, not a claim that those cores are already packaged or tested.
Each new recipe must preserve its upstream license and pass its own CI build.
