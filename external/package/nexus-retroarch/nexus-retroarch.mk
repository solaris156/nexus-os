################################################################################
# NEXUS RetroArch package
################################################################################

NEXUS_RETROARCH_VERSION = 4b74434a30c534c763b60ba4cc16f6a94a611c5f
NEXUS_RETROARCH_SITE = $(call github,libretro,RetroArch,$(NEXUS_RETROARCH_VERSION))
NEXUS_RETROARCH_LICENSE = GPL-3.0+
NEXUS_RETROARCH_LICENSE_FILES = COPYING
NEXUS_RETROARCH_DEPENDENCIES = host-pkgconf dejavu flac sdl2 alsa-lib freetype zlib libdrm mesa3d udev
NEXUS_RETROARCH_PATCH = https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/000-input_sort_devices.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/001-avoid_x11.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/002-fix_configure.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/003-coreinfos.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/004-cheevos-sounds.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/005-extend-udev-buttons.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/006-drm-conn.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/007-drm-libgo-resolution.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/008-drm-resolution.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/009-disable-drm-resolution-adaptation.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/010-pad-lots-buttons.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/011-include_rga.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/012-cheevos-screenshot-filename.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/013-remapcommon.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/014-input_sort_devices.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/015-mousebuttons.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/016-mouse-can-have-key.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/017-disable-autoconfig-to-remove-messages.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/018-disable-draw-splash-screen.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/019-disable-wayland-events-by-wayland.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/020-disable-gamemode.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/021-switchres-kmsdrm-relax.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/022-achievementcall.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/023-change-dot-config-path-to-configs.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/024-homogen-entry-savestatepath.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/025-fix-glslang-linking.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/026-fix-gl-common-include.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/027-udev-pedals-full-travel.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/028-udev-trigger-axis-index.patch https://raw.githubusercontent.com/batocera-linux/batocera.linux/9d095092efac5fcda7478e77b3becdba81a01006/package/batocera/emulators/retroarch/retroarch/029-ffmpeg-9-supported-config.patch

NEXUS_RETROARCH_CONF_OPTS = --prefix=/usr --disable-oss --disable-qt --disable-pulse --disable-ffmpeg --enable-threads \
	--disable-ozone --enable-xmb --disable-discord --enable-flac --enable-lua \
	--disable-networking --enable-translate --enable-rgui --disable-cdrom \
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
