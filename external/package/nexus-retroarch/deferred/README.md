# Deferred RetroArch patches

Patches in this directory are retained for provenance but are not applied by
Buildroot. A patch may be reactivated only after its backend is selected by
NEXUS and its behavior is validated against the pinned RetroArch source.

- `008-007-drm-libgo-resolution.patch.disabled`: optional libgo2 display
  backend. NEXUS RG40XX H uses GL + KMS, so this backend-specific change is
  outside the selected graphics path.
- `009-008-drm-resolution-early-modeset.patch.disabled`: calls
  `drmModeSetCrtc()` during encoder discovery, before RetroArch has created
  the GBM scanout surface. The actual KMS modeset belongs in
  `gfx_ctx_drm_set_video_mode()` after the GBM buffer is available.

The original patch copies are also preserved under `upstream/`.
