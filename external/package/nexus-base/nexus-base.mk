################################################################################
# NEXUS OS base utilities
################################################################################

NEXUS_BASE_VERSION = 1.0
NEXUS_BASE_SITE = $(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-base/src
NEXUS_BASE_SITE_METHOD = local
NEXUS_BASE_LICENSE = MIT
NEXUS_BASE_LICENSE_FILES = LICENSE

define NEXUS_BASE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/nexus-diagnostics $(TARGET_DIR)/usr/sbin/nexus-diagnostics
	$(INSTALL) -D -m 0644 $(@D)/nexus-release $(TARGET_DIR)/etc/nexus-release
	$(INSTALL) -D -m 0644 $(@D)/motd $(TARGET_DIR)/etc/motd
	$(INSTALL) -D -m 0755 $(NEXUS_BASE_PKGDIR)/S02nexus-data $(TARGET_DIR)/etc/init.d/S02nexus-data
endef

$(eval $(generic-package))
