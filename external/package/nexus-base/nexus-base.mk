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
	$(INSTALL) -D -m 0755 $(NEXUS_BASE_PKGDIR)/nexus-suspend $(TARGET_DIR)/usr/bin/nexus-suspend
	$(INSTALL) -D -m 0755 $(NEXUS_BASE_PKGDIR)/nexus-update $(TARGET_DIR)/usr/bin/nexus-update
	$(INSTALL) -D -m 0755 $(NEXUS_BASE_PKGDIR)/nexus-game-switcher $(TARGET_DIR)/usr/bin/nexus-game-switcher
	$(INSTALL) -D -m 0755 $(NEXUS_BASE_PKGDIR)/nexus-led $(TARGET_DIR)/usr/bin/nexus-led
	$(INSTALL) -D -m 0755 $(NEXUS_BASE_PKGDIR)/nexus-panel-swap $(TARGET_DIR)/usr/bin/nexus-panel-swap
	$(INSTALL) -D -m 0755 $(NEXUS_BASE_PKGDIR)/nexus-bluetooth $(TARGET_DIR)/usr/bin/nexus-bluetooth
	$(INSTALL) -D -m 0755 $(NEXUS_BASE_PKGDIR)/S50nexus-bluetooth $(TARGET_DIR)/etc/init.d/S50nexus-bluetooth
	$(INSTALL) -D -m 0644 $(@D)/nexus-release $(TARGET_DIR)/etc/nexus-release
	$(INSTALL) -D -m 0644 $(@D)/motd $(TARGET_DIR)/etc/motd
	$(INSTALL) -D -m 0644 $(NEXUS_BASE_PKGDIR)/nexus-locale.sh $(TARGET_DIR)/etc/profile.d/nexus-locale.sh
	$(INSTALL) -D -m 0755 $(NEXUS_BASE_PKGDIR)/S02nexus-data $(TARGET_DIR)/etc/init.d/S02nexus-data
	$(INSTALL) -D -m 0755 $(NEXUS_BASE_PKGDIR)/S40nexus-wifi $(TARGET_DIR)/etc/init.d/S40nexus-wifi
	$(INSTALL) -D -m 0755 $(NEXUS_BASE_PKGDIR)/S03nexus-sd2 $(TARGET_DIR)/etc/init.d/S03nexus-sd2
	$(INSTALL) -D -m 0755 $(NEXUS_BASE_PKGDIR)/nexus-sd2 $(TARGET_DIR)/usr/bin/nexus-sd2
	$(INSTALL) -D -m 0755 $(NEXUS_BASE_PKGDIR)/nexus-performance $(TARGET_DIR)/usr/bin/nexus-performance
	$(INSTALL) -D -m 0755 $(NEXUS_BASE_PKGDIR)/nexus-wifi $(TARGET_DIR)/usr/bin/nexus-wifi
	$(INSTALL) -D -m 0600 $(NEXUS_BASE_PKGDIR)/wpa_supplicant.conf $(TARGET_DIR)/etc/wpa_supplicant.conf
endef

$(eval $(generic-package))
