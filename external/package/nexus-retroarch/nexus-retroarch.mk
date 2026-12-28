################################################################################
# NEXUS RetroArch package
################################################################################

NEXUS_RETROARCH_VERSION = 4b74434a30c534c763b60ba4cc16f6a94a611c5f
NEXUS_RETROARCH_SITE = $(call github,libretro,RetroArch,$(NEXUS_RETROARCH_VERSION))
NEXUS_RETROARCH_LICENSE = GPL-3.0+
NEXUS_RETROARCH_LICENSE_FILES = COPYING
NEXUS_RETROARCH_DEPENDENCIES = host-pkgconf dejavu flac sdl2 alsa-lib freetype zlib libdrm mesa3d udev
NEXUS_RETROARCH_PATCH = \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/001-000-input_sort_devices.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/002-001-avoid_x11.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/003-002-fix_configure.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/004-003-coreinfos.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/005-004-cheevos-sounds.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/006-005-extend-udev-buttons.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/007-006-drm-conn.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/008-007-drm-libgo-resolution.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/009-008-drm-resolution.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/010-009-disable-drm-resolution-adaptation.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/011-010-pad-lots-buttons.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/012-011-include_rga.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/013-012-cheevos-screenshot-filename.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/014-013-remapcommon.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/015-014-input_sort_devices.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/016-015-mousebuttons.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/017-016-mouse-can-have-key.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/018-018-disable-draw-splash-screen.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/019-019-disable-wayland-events-by-wayland.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/020-020-disable-gamemode.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/021-021-switchres-kmsdrm-relax.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/022-022-achievementcall.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/023-023-change-dot-config-path-to-configs.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/024-024-homogen-entry-savestatepath.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/025-025-fix-glslang-linking.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/026-026-fix-gl-common-include.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/027-027-udev-pedals-full-travel.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/028-028-udev-trigger-axis-index.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/upstream/029-029-ffmpeg-9-supported-config.patch \
	$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch/local-patches/030-nci-bind-loopback.patch

NEXUS_RETROARCH_CONF_OPTS = --prefix=/usr --disable-oss --disable-qt --disable-pulse --disable-ffmpeg --enable-threads \
	--disable-ozone --enable-xmb --disable-discord --enable-flac --enable-lua \
	--enable-networking --enable-translate --enable-rgui --disable-cdrom \
	--enable-zlib --disable-builtinzlib --enable-alsa --enable-freetype \
	--enable-kms --enable-sdl2 --disable-wayland --disable-x11 --disable-vulkan \
	--disable-opengl --enable-opengles --enable-opengles3 --enable-egl --enable-neon

NEXUS_RETROARCH_TARGET_CFLAGS = -DEGL_NO_X11

define NEXUS_RETROARCH_CONFIGURE_CMDS
	(cd $(@D); rm -rf config.cache; \
		$(TARGET_CONFIGURE_ARGS) \
		$(TARGET_CONFIGURE_OPTS) \
		CFLAGS="$(TARGET_CFLAGS) $(NEXUS_RETROARCH_TARGET_CFLAGS)" \
		LDFLAGS="$(TARGET_LDFLAGS) -lc" \
		./configure $(NEXUS_RETROARCH_CONF_OPTS))
endef

define NEXUS_RETROARCH_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" LD="$(TARGET_LD)" -C $(@D)/
	$(TARGET_MAKE_ENV) $(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" LD="$(TARGET_LD)" -C $(@D)/gfx/video_filters
	$(TARGET_MAKE_ENV) $(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" LD="$(TARGET_LD)" -C $(@D)/libretro-common/audio/dsp_filters
endef

define NEXUS_RETROARCH_INSTALL_TARGET_CMDS
	$(MAKE) CXX="$(TARGET_CXX)" -C $(@D) DESTDIR=$(TARGET_DIR) install
	mkdir -p $(TARGET_DIR)/usr/share/video_filters
	cp $(@D)/gfx/video_filters/*.so $(TARGET_DIR)/usr/share/video_filters/
	cp $(@D)/gfx/video_filters/*.filt $(TARGET_DIR)/usr/share/video_filters/
	mkdir -p $(TARGET_DIR)/usr/share/audio_filters
	cp $(@D)/libretro-common/audio/dsp_filters/*.so $(TARGET_DIR)/usr/share/audio_filters/
	cp $(@D)/libretro-common/audio/dsp_filters/*.dsp $(TARGET_DIR)/usr/share/audio_filters/
	$(INSTALL) -D -m 0644 $(NEXUS_RETROARCH_PKGDIR)/retroarch.cfg $(TARGET_DIR)/etc/nexus/retroarch.cfg
endef

$(eval $(generic-package))
