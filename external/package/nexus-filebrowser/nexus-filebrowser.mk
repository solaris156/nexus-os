################################################################################
# NEXUS File Browser - pinned upstream ARM64 release binary
################################################################################
NEXUS_FILEBROWSER_VERSION = 2.63.23
NEXUS_FILEBROWSER_SOURCE = linux-arm64-filebrowser.tar.gz
NEXUS_FILEBROWSER_SITE = https://github.com/filebrowser/filebrowser/releases/download/v$(NEXUS_FILEBROWSER_VERSION)
NEXUS_FILEBROWSER_LICENSE = Apache-2.0
NEXUS_FILEBROWSER_LICENSE_FILES = LICENSE
NEXUS_FILEBROWSER_INSTALL_TARGET = YES

define NEXUS_FILEBROWSER_EXTRACT_CMDS
	mkdir -p $(@D)
	$(TAR) -xzf $(NEXUS_FILEBROWSER_DL_DIR)/$(NEXUS_FILEBROWSER_SOURCE) -C $(@D)
endef

define NEXUS_FILEBROWSER_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/filebrowser $(TARGET_DIR)/usr/bin/filebrowser
endef

$(eval $(generic-package))
