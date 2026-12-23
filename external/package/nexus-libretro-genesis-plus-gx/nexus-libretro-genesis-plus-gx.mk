################################################################################
# Genesis Plus GX libretro core
################################################################################

NEXUS_LIBRETRO_GENESIS_PLUS_GX_VERSION = 51348f65738b0c75f4b8b4488fbc67645e3769af
NEXUS_LIBRETRO_GENESIS_PLUS_GX_SITE = https://github.com/libretro/Genesis-Plus-GX.git
NEXUS_LIBRETRO_GENESIS_PLUS_GX_SITE_METHOD = git
NEXUS_LIBRETRO_GENESIS_PLUS_GX_LICENSE = GPL-2.0
NEXUS_LIBRETRO_GENESIS_PLUS_GX_LICENSE_FILES = LICENSE.txt

define NEXUS_LIBRETRO_GENESIS_PLUS_GX_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(TARGET_CONFIGURE_OPTS) $(MAKE) -C $(@D) \
		-f Makefile.libretro platform=unix \
		CC="$(TARGET_CC)" CXX="$(TARGET_CXX)" AR="$(TARGET_AR)" \
		RANLIB="$(TARGET_RANLIB)" STRIP="$(TARGET_STRIP)" \
		CFLAGS="$(TARGET_CFLAGS)" CXXFLAGS="$(TARGET_CXXFLAGS)" \
		LDFLAGS="$(TARGET_LDFLAGS)"
endef

define NEXUS_LIBRETRO_GENESIS_PLUS_GX_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/genesis_plus_gx_libretro.so \
		$(TARGET_DIR)/usr/lib/libretro/genesis_plus_gx_libretro.so
endef

$(eval $(generic-package))
