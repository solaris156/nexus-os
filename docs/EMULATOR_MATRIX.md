# NEXUS OS — Emulator Compatibility Matrix

## Purpose

Track emulator/core candidates separately from confirmed support. Discovery in StockMod is evidence that files exist there, not proof of performance, ABI compatibility, redistribution rights, or suitability for NEXUS OS.

## Current NEXUS baseline

The current Buildroot defconfig enables RetroArch with Gambatte, FCEUmm, and mGBA, plus PPSSPP. These are the initial integration targets.

## Candidate matrix

| Platform | Candidate | Current status | Next validation |
|---|---|---|---|
| GB/GBC | Gambatte | Enabled in NEXUS config | Boot, audio, save states, latency |
| GBA | mGBA | Enabled in NEXUS config | Performance, audio, save states |
| NES | FCEUmm | Enabled in NEXUS config | Input, audio, compatibility |
| SNES | Snes9x | Candidate observed in StockMod | Build, license, performance |
| Mega Drive | Genesis Plus GX / PicoDrive | Candidate observed in StockMod | Build, accuracy/performance |
| PS1 | PCSX-ReARMed | Candidate observed in StockMod | BIOS flow, renderer, performance |
| Arcade | FBNeo / MAME | Candidate observed in StockMod | Scope, ROM/legal separation, performance |
| Nintendo DS | melonDS | Candidate observed in StockMod | 2D/3D performance, controls |
| Dreamcast | Flycast | Candidate observed in StockMod | Renderer, memory, frame pacing |
| N64 | Mupen64Plus Next | Candidate observed in StockMod | Core options, game-by-game tests |
| DOS | DOSBox Pure | Candidate observed in StockMod | Keyboard overlay and mapping |
| Adventures | ScummVM | Candidate observed in StockMod | Data files and controller UX |

## Integration rules

- Do not copy StockMod binaries or proprietary vendor libraries into NEXUS.
- Build against the NEXUS toolchain and current userspace ABI.
- Record upstream project, exact version/commit, license, patches, and build options.
- Keep BIOS and game files user-supplied; do not bundle copyrighted content.
- Add one core at a time and preserve reproducible Buildroot package definitions.
- Measure performance on RG40XX H; do not infer it from another device or OS.

## Test record template

For each candidate record: device revision, NEXUS commit, kernel, core version, game/test content legally supplied by tester, resolution, renderer, average FPS, frame-time stability, audio status, input status, save/load status, thermal behaviour, and known issues.

## First milestone

Stabilize the three already enabled RetroArch cores and PPSSPP before expanding the default image. Then add SNES and Mega Drive candidates in separate, reviewable commits.
