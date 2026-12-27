################################################################################
# NEXUS Syncthing - pinned upstream ARM64 release binary
################################################################################
NEXUS_SYNCTHING_VERSION = 2.2.0
NEXUS_SYNCTHING_SOURCE = syncthing-linux-arm64-v$(NEXUS_SYNCTHING_VERSION).tar.gz
NEXUS_SYNCTHING_SITE = https://github.com/syncthing/syncthing/releases/download/v$(NEXUS_SYNCTHING_VERSION)
NEXUS_SYNCTHING_LICENSE = MPL-2.0
NEXUS_SYNCTHING_LICENSE_FILES = LICENSE
NEXUS_SYNCTHING_INSTALL_TARGET = YES

define NEXUS_SYNCTHING_EXTRACT_CMDS
	mkdir -p $(@D)
	$(TAR) -xzf $(DL_DIR)/$(NEXUS_SYNCTHING_SOURCE) --strip-components=1 -C $(@D)
endef

define NEXUS_SYNCTHING_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/syncthing $(TARGET_DIR)/usr/bin/syncthing
	$(INSTALL) -D -m 0755 $(NEXUS_SYNCTHING_PKGDIR)/nexus-syncthing $(TARGET_DIR)/usr/bin/nexus-syncthing
endef

$(eval $(generic-package))
