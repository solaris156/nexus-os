################################################################################
# FCEUmm libretro core
################################################################################

NEXUS_LIBRETRO_FCEUMM_VERSION = fb919fb6fa881aaa6279b765d480220579e5c606
NEXUS_LIBRETRO_FCEUMM_SITE = https://github.com/libretro/libretro-fceumm.git
NEXUS_LIBRETRO_FCEUMM_SITE_METHOD = git
NEXUS_LIBRETRO_FCEUMM_LICENSE = GPL-2.0+
NEXUS_LIBRETRO_FCEUMM_LICENSE_FILES = Copying

define NEXUS_LIBRETRO_FCEUMM_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(TARGET_CONFIGURE_OPTS) $(MAKE) -C $(@D) \
		-f Makefile.libretro platform=unix \
		CC="$(TARGET_CC)" CXX="$(TARGET_CXX)" AR="$(TARGET_AR)" \
		RANLIB="$(TARGET_RANLIB)" STRIP="$(TARGET_STRIP)" \
		CFLAGS="$(TARGET_CFLAGS)" CXXFLAGS="$(TARGET_CXXFLAGS)" \
		LDFLAGS="$(TARGET_LDFLAGS)"
endef

define NEXUS_LIBRETRO_FCEUMM_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/fceumm_libretro.so \
		$(TARGET_DIR)/usr/lib/libretro/fceumm_libretro.so
endef

$(eval $(generic-package))
