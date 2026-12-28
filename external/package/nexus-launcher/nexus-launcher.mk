################################################################################
# NEXUS OS SDL2 launcher
################################################################################

NEXUS_LAUNCHER_VERSION = 0.1.0
NEXUS_LAUNCHER_SITE = $(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-launcher/src
NEXUS_LAUNCHER_SITE_METHOD = local
NEXUS_LAUNCHER_DEPENDENCIES = sdl2 sdl2_ttf
NEXUS_LAUNCHER_LICENSE = MIT
NEXUS_LAUNCHER_LICENSE_FILES = LICENSE

# Keep the CMake package's default install step: it installs the launcher
# executable into $(TARGET_DIR)/usr/bin. Install only NEXUS-specific data
# and the init script in a post-install hook.
define NEXUS_LAUNCHER_INSTALL_CONFIG
	$(INSTALL) -D -m 0644 $(@D)/systems.conf $(TARGET_DIR)/etc/nexus/systems.conf
	$(INSTALL) -D -m 0755 $(NEXUS_LAUNCHER_PKGDIR)/S99nexus-launcher $(TARGET_DIR)/etc/init.d/S99nexus-launcher
endef
NEXUS_LAUNCHER_POST_INSTALL_TARGET_HOOKS += NEXUS_LAUNCHER_INSTALL_CONFIG

$(eval $(cmake-package))
