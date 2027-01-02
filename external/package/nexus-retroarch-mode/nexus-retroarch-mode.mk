################################################################################
# NEXUS RetroArch mode compatibility layer
################################################################################
NEXUS_RETROARCH_MODE_VERSION = 1.0
NEXUS_RETROARCH_MODE_SITE = $(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-retroarch-mode/src
NEXUS_RETROARCH_MODE_SITE_METHOD = local
NEXUS_RETROARCH_MODE_LICENSE = MIT

define NEXUS_RETROARCH_MODE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/nexus-retroarch-mode $(TARGET_DIR)/usr/bin/nexus-retroarch-mode
endef

$(eval $(generic-package))
