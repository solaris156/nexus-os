################################################################################
# NEXUS RetroArch package
################################################################################

NEXUS_RETROARCH_VERSION = 4b74434a30c534c763b60ba4cc16f6a94a611c5f
NEXUS_RETROARCH_SITE = $(call github,libretro,RetroArch,$(NEXUS_RETROARCH_VERSION))
NEXUS_RETROARCH_LICENSE = GPL-3.0+
NEXUS_RETROARCH_LICENSE_FILES = COPYING
NEXUS_RETROARCH_DEPENDENCIES = host-pkgconf dejavu flac sdl2 alsa-lib freetype zlib libdrm mesa3d udev
# Buildroot applies the numbered top-level *.patch files in this package directory.


NEXUS_RETROARCH_CONF_OPTS = --prefix=/usr --disable-oss --disable-qt --disable-pulse --disable-ffmpeg --enable-threads \
	--disable-ozone --enable-xmb --disable-discord --enable-flac --enable-lua \
	--enable-networking --enable-translate --enable-rgui --disable-cdrom \
	--enable-zlib --disable-builtinzlib --enable-alsa --enable-freetype \
	--enable-kms --enable-sdl2 --disable-wayland --disable-x11 --disable-vulkan \
	--disable-opengl --enable-opengles --enable-opengles3 --enable-egl --enable-neon

# RetroArch's qb config adds /usr/lib64 as a native host search path unless
# CROSS_COMPILE is set. Buildroot uses cross compilers without exporting that
# variable, so mark this configure invocation explicitly as cross-compilation.
# This prevents host library paths from contaminating target EGL header checks.
NEXUS_RETROARCH_TARGET_CFLAGS = -DEGL_NO_X11 -I$(STAGING_DIR)/usr/include

# RetroArch's qb scripts do not consume Buildroot's PKG_CONFIG variable.
# They use PKG_CONF_PATH; without it, optional package probes are skipped and
# explicitly enabled ALSA is incorrectly reported as unavailable. Use
# Buildroot's host wrapper, which already scopes pkgconf to the target sysroot.
NEXUS_RETROARCH_PKG_CONF_PATH = $(HOST_DIR)/bin/pkg-config

define NEXUS_RETROARCH_CONFIGURE_CMDS
	(cd $(@D); rm -rf config.cache; \
		PKG_CONF_PATH="$(NEXUS_RETROARCH_PKG_CONF_PATH)" \
		CROSS_COMPILE=1 \
		$(TARGET_CONFIGURE_ARGS) \
		$(TARGET_CONFIGURE_OPTS) \
		CPPFLAGS="$(TARGET_CPPFLAGS) -I$(STAGING_DIR)/usr/include" \
		CFLAGS="$(TARGET_CFLAGS) $(NEXUS_RETROARCH_TARGET_CFLAGS)" \
		LDFLAGS="$(TARGET_LDFLAGS) -lc" \
		./configure $(NEXUS_RETROARCH_CONF_OPTS) || { \
			echo "=== NEXUS RetroArch configure.log ==="; \
			cat config.log; \
			exit 1; \
		})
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
