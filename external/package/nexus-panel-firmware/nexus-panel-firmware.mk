################################################################################
# NEXUS RG40XX H LCD panel firmware
################################################################################

NEXUS_PANEL_FIRMWARE_VERSION = 1
NEXUS_PANEL_FIRMWARE_SITE = $(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-panel-firmware/src
NEXUS_PANEL_FIRMWARE_SITE_METHOD = local
NEXUS_PANEL_FIRMWARE_LICENSE = GPL-3.0-only
NEXUS_PANEL_FIRMWARE_LICENSE_FILES = LICENSE
NEXUS_PANEL_FIRMWARE_DEPENDENCIES = host-python3

define NEXUS_PANEL_FIRMWARE_INSTALL_TARGET_CMDS
	mkdir -p $(@D)/firmware/panels
	$(HOST_DIR)/bin/python3 $(@D)/make_panel_h700.py \
		$(@D)/panels/anbernic,rg40xx-panel.json \
		$(@D)/firmware/panels/anbernic,rg40xx-panel.panel
	$(HOST_DIR)/bin/python3 $(@D)/make_panel_h700.py \
		$(@D)/panels/anbernic,rg40xx-v2-panel.json \
		$(@D)/firmware/panels/anbernic,rg40xx-v2-panel.panel
	$(INSTALL) -D -m 0644 $(@D)/firmware/panels/anbernic,rg40xx-panel.panel \
		$(TARGET_DIR)/lib/firmware/panels/anbernic,rg40xx-panel.panel
	$(INSTALL) -D -m 0644 $(@D)/firmware/panels/anbernic,rg40xx-v2-panel.panel \
		$(TARGET_DIR)/lib/firmware/panels/anbernic,rg40xx-v2-panel.panel
endef

$(eval $(generic-package))
