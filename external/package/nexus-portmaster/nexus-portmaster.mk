################################################################################
# Official PortMaster GUI + HarbourMaster bundle
################################################################################

NEXUS_PORTMASTER_VERSION = 2026.12.16-1557
NEXUS_PORTMASTER_SITE = https://github.com/PortsMaster/PortMaster-GUI/releases/download/$(NEXUS_PORTMASTER_VERSION)
NEXUS_PORTMASTER_SITE_METHOD = wget
NEXUS_PORTMASTER_SOURCE = PortMaster.zip
NEXUS_PORTMASTER_LICENSE = MIT
NEXUS_PORTMASTER_LICENSE_FILES = LICENSE
NEXUS_PORTMASTER_DEPENDENCIES = python3 sdl2 host-unzip

# Buildroot's generic-package extraction does not handle this ZIP payload
# consistently. Extract it explicitly into the package build directory.
# NEXUS_PORTMASTER_DL_DIR is provided by Buildroot's generic-package infrastructure.
define NEXUS_PORTMASTER_EXTRACT_CMDS
	$(UNZIP) -q $(NEXUS_PORTMASTER_DL_DIR)/$(NEXUS_PORTMASTER_SOURCE) -d $(@D)
endef

define NEXUS_PORTMASTER_ADD_LICENSE
	cp $(NEXUS_PORTMASTER_PKGDIR)/LICENSE $(@D)/LICENSE
endef
NEXUS_PORTMASTER_POST_EXTRACT_HOOKS += NEXUS_PORTMASTER_ADD_LICENSE

define NEXUS_PORTMASTER_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/nexus-portmaster
	cp -a $(@D)/PortMaster $(TARGET_DIR)/usr/share/nexus-portmaster/
	echo "$(NEXUS_PORTMASTER_VERSION)" > $(TARGET_DIR)/usr/share/nexus-portmaster/version
	$(INSTALL) -D -m 0755 $(NEXUS_PORTMASTER_PKGDIR)/S03nexus-portmaster $(TARGET_DIR)/etc/init.d/S03nexus-portmaster
	$(INSTALL) -D -m 0755 $(NEXUS_PORTMASTER_PKGDIR)/nexus-portmaster $(TARGET_DIR)/usr/bin/nexus-portmaster
endef

$(eval $(generic-package))
