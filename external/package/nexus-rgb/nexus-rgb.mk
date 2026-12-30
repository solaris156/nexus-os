################################################################################
# NEXUS RGB hardware backend
# Adapted from nuubOS nuubos-rgb (GPL-3.0-or-later).
################################################################################

NEXUS_RGB_VERSION = 2.0
NEXUS_RGB_SITE = $(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-rgb/src
NEXUS_RGB_SITE_METHOD = local
NEXUS_RGB_LICENSE = GPL-3.0+
NEXUS_RGB_LICENSE_FILES = LICENSE

define NEXUS_RGB_BUILD_CMDS
	$(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) \
		-std=c11 -D_GNU_SOURCE -Wall -Wextra -Werror \
		$(@D)/rgb_common.c $(@D)/rgbd.c \
		-o $(@D)/nexus-rgbd
	$(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) \
		-std=c11 -D_GNU_SOURCE -Wall -Wextra -Werror \
		$(@D)/rgb_common.c $(@D)/rgbctl.c \
		-o $(@D)/nexus-rgbctl
endef

define NEXUS_RGB_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/nexus-rgbd \
		$(TARGET_DIR)/usr/sbin/nexus-rgbd
	$(INSTALL) -D -m 0755 $(@D)/nexus-rgbctl \
		$(TARGET_DIR)/usr/bin/nexus-rgbctl
	$(INSTALL) -D -m 0755 $(@D)/S07nexus-rgb \
		$(TARGET_DIR)/etc/init.d/S07nexus-rgb
endef

$(eval $(generic-package))
