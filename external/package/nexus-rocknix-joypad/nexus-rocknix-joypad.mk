################################################################################
# ROCKNIX single-ADC H700 joypad driver
################################################################################

NEXUS_ROCKNIX_JOYPAD_VERSION = ac1be0fa0c4e1f7feb9a900fc428d7ac6014029c
NEXUS_ROCKNIX_JOYPAD_SITE = $(call github,ROCKNIX,rocknix-joypad,$(NEXUS_ROCKNIX_JOYPAD_VERSION))
NEXUS_ROCKNIX_JOYPAD_LICENSE = GPL-2.0-or-later
NEXUS_ROCKNIX_JOYPAD_MODULE_SUBDIRS = .
NEXUS_ROCKNIX_JOYPAD_MODULE_MAKE_OPTS = DEVICE=H700

$(eval $(kernel-module))
$(eval $(generic-package))
