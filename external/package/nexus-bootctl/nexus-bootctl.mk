################################################################################
#
# nexus-bootctl
#
################################################################################

NEXUS_BOOTCTL_VERSION = 1
NEXUS_BOOTCTL_SITE = $(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-bootctl/src
NEXUS_BOOTCTL_SITE_METHOD = local
NEXUS_BOOTCTL_LICENSE = GPL-2.0-only
NEXUS_BOOTCTL_LICENSE_FILES = LICENSE

define NEXUS_BOOTCTL_BUILD_CMDS
	$(TARGET_CC) $(TARGET_CFLAGS) -std=gnu11 -Os -Wall -Wextra -Werror \
		-I$(@D) -o $(@D)/ppbootctl $(@D)/ppbootctl.c $(TARGET_LDFLAGS)
endef

define NEXUS_BOOTCTL_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/ppbootctl $(TARGET_DIR)/usr/sbin/ppbootctl
endef

$(eval $(generic-package))
