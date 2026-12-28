################################################################################
# NEXUS rclone - pinned upstream ARM64 release binary
################################################################################
NEXUS_RCLONE_VERSION = 1.76.1
NEXUS_RCLONE_SOURCE = rclone-v$(NEXUS_RCLONE_VERSION)-linux-arm64.zip
NEXUS_RCLONE_SITE = https://github.com/rclone/rclone/releases/download/v$(NEXUS_RCLONE_VERSION)
NEXUS_RCLONE_LICENSE = MIT
NEXUS_RCLONE_DEPENDENCIES = host-unzip
NEXUS_RCLONE_INSTALL_TARGET = YES

define NEXUS_RCLONE_EXTRACT_CMDS
	mkdir -p $(@D)
	$(HOST_DIR)/bin/unzip -q $(NEXUS_RCLONE_DL_DIR)/$(NEXUS_RCLONE_SOURCE) -d $(@D)
endef
define NEXUS_RCLONE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/rclone-v$(NEXUS_RCLONE_VERSION)-linux-arm64/rclone $(TARGET_DIR)/usr/bin/rclone
endef

$(eval $(generic-package))
