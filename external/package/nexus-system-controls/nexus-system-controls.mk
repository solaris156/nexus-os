NEXUS_SYSTEM_CONTROLS_VERSION = 1.0
NEXUS_SYSTEM_CONTROLS_SITE = $(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-system-controls
NEXUS_SYSTEM_CONTROLS_SITE_METHOD = local
NEXUS_SYSTEM_CONTROLS_LICENSE = GPL-2.0-or-later

NEXUS_SYSTEM_CONTROLS_SCRIPTS = rg40xxh-frontend rg40xxh-volume rg40xxh-hdmi rg40xxh-suspend rg40xxh-killemu rg40xxh-panel

define NEXUS_SYSTEM_CONTROLS_BUILD_CMDS
	$(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) -Wall -Wextra -o $(@D)/rg40xxh-hotkeyd $(@D)/src/rg40xxh-hotkeyd.c
endef

define NEXUS_SYSTEM_CONTROLS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/rg40xxh-hotkeyd $(TARGET_DIR)/usr/bin/rg40xxh-hotkeyd
	for s in $(NEXUS_SYSTEM_CONTROLS_SCRIPTS); do \
		$(INSTALL) -D -m 0755 $(@D)/files/$$s $(TARGET_DIR)/usr/bin/$$s || exit 1; \
	done
	$(INSTALL) -D -m 0755 $(@D)/files/shutdown $(TARGET_DIR)/usr/sbin/shutdown
endef

$(eval $(generic-package))
