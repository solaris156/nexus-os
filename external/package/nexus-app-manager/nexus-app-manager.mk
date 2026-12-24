################################################################################
# NEXUS OS App Manager (CLI + SDL2 interface + PortMaster adapter)
################################################################################
NEXUS_APP_MANAGER_VERSION = 0.1.1
NEXUS_APP_MANAGER_SITE = $(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-app-manager/src
NEXUS_APP_MANAGER_SITE_METHOD = local
NEXUS_APP_MANAGER_LICENSE = MIT
NEXUS_APP_MANAGER_LICENSE_FILES = LICENSE
NEXUS_APP_MANAGER_DEPENDENCIES = python3 sdl2 sdl2_ttf
define NEXUS_APP_MANAGER_INSTALL_TARGET_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D)/build DESTDIR=$(TARGET_DIR) install
endef
$(eval $(cmake-package))
