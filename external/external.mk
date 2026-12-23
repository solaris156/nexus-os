# Include all NEXUS OS Buildroot package makefiles.
include $(sort $(wildcard $(BR2_EXTERNAL_NEXUS_PATH)/package/*/*.mk))
