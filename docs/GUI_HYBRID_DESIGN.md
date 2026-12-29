# NEXUS OS — Hybrid GUI Design

## Decision

The default experience is a controller-first, full-screen gaming interface. XFCE is optional and must be started explicitly from the applications/settings area. The system must remain usable without a mouse or keyboard.

## Existing baseline

The current branch baseline contains an SDL2/KMS-oriented NEXUS launcher, Polish system identity, RetroArch integration, battery/charging presentation, application and PortMaster entries, and game-resume support. The Buildroot configuration enables both SDL2 and SDL3 KMSDRM packages; this is a compatibility risk to resolve before choosing a single runtime stack.

## Main navigation

1. Home — recently played, resume last game, favourites.
2. Library — systems and ROM lists, search, sorting, artwork.
3. Applications — PortMaster and installed native applications.
4. Tools — scraper, saves, sync, diagnostics.
5. Settings — controls, display, audio, network, storage, performance.
6. Optional desktop — launch XFCE on demand; return to launcher cleanly.

## Interaction requirements

- D-pad navigation and clear focus state.
- A = confirm, B = back; mappings must be configurable.
- Long-press and hotkey actions must not conflict with emulator hotkeys.
- Every screen must be usable at 640x480.
- UI text defaults to Polish, with a path to localization.
- Avoid depending on X11/Wayland in the default console session.

## Implementation sequence

1. Audit existing launcher source and avoid replacing working input, battery, and DRM-release paths.
2. Define navigation/state model and reusable UI components.
3. Add library metadata model and artwork cache.
4. Add application/settings pages.
5. Add explicit XFCE start/stop integration only after session ownership and DRM handoff are tested.

## Acceptance checks

- Launcher starts on the target display at 640x480.
- All primary actions are reachable using the handheld controls.
- Returning from an emulator or PortMaster restores the launcher.
- XFCE is not started by default and does not block the console UI.
- No new dependency silently introduces a desktop display server into the default boot path.

## Open questions

- Confirm SDL2 versus SDL3 for the launcher; do not link both without a deliberate migration plan.
- Confirm actual button mapping and available artwork storage budget on device.
- Validate optional XFCE resource use and clean DRM handoff on RG40XX H.
