################################################################################
# Gambatte libretro core
################################################################################

NEXUS_LIBRETRO_GAMBATTE_VERSION = c0d68b5558324305da54bd5d1a31af66c4b0bf5a
NEXUS_LIBRETRO_GAMBATTE_SITE = https://github.com/libretro/gambatte-libretro.git
NEXUS_LIBRETRO_GAMBATTE_SITE_METHOD = git
NEXUS_LIBRETRO_GAMBATTE_LICENSE = GPL-2.0+
NEXUS_LIBRETRO_GAMBATTE_LICENSE_FILES = COPYING

define NEXUS_LIBRETRO_GAMBATTE_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(TARGET_CONFIGURE_OPTS) $(MAKE) -C $(@D) \
		-f Makefile.libretro platform=unix \
		CC="$(TARGET_CC)" CXX="$(TARGET_CXX)" AR="$(TARGET_AR)" \
		RANLIB="$(TARGET_RANLIB)" STRIP="$(TARGET_STRIP)" \
		CFLAGS="$(TARGET_CFLAGS)" CXXFLAGS="$(TARGET_CXXFLAGS)" \
		LDFLAGS="$(TARGET_LDFLAGS)"
endef

define NEXUS_LIBRETRO_GAMBATTE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/gambatte_libretro.so \
		$(TARGET_DIR)/usr/lib/libretro/gambatte_libretro.so
endef

$(eval $(generic-package))
