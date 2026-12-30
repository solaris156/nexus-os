# NEXUS OS — Game Scraper Design

## Goal
Enrich the local game library with artwork and metadata while keeping the handheld usable offline.

## Data model
Each game entry should support:
- Stable local game identifier and ROM path.
- Display title and platform.
- Region and release year when known.
- Short description and genre tags.
- Box art and screenshot cache paths.
- Metadata source and retrieval timestamp.

## Behaviour
- Scan only configured ROM directories.
- Allow manual matching when filenames are ambiguous.
- Cache artwork locally and use placeholders when offline.
- Do not rename or move ROM files automatically.
- Provide per-game refresh and bulk refresh with progress.
- Keep provider credentials outside logs and exported support bundles.

## Legal and privacy
Use metadata providers according to their terms. Do not download or distribute ROMs or BIOS files. Do not bundle copyrighted media in system images.

## Implementation stages
1. Inspect current launcher library model and storage layout.
2. Define provider-neutral metadata schema.
3. Implement local scan and manual matching.
4. Add one provider adapter after reviewing its API and terms.
5. Add artwork cache limits and offline behaviour.

## Acceptance
A scan never modifies game files, metadata failures do not block launching, and cached libraries remain browsable offline.
