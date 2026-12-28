################################################################################
#
# nexus-ab-boot-files
#
################################################################################

NEXUS_AB_BOOT_FILES_VERSION = 1
NEXUS_AB_BOOT_FILES_SITE = $(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-ab-boot-files/src
NEXUS_AB_BOOT_FILES_SITE_METHOD = local
NEXUS_AB_BOOT_FILES_DEPENDENCIES = linux host-dtc

define NEXUS_AB_BOOT_FILES_INSTALL_TARGET_CMDS
	set -e; \
	boot="$(TARGET_DIR)/boot"; \
	mkdir -p "$$boot/extlinux"; \
	cp "$(BINARIES_DIR)/Image" "$$boot/Image"; \
	cp "$(BINARIES_DIR)/sun50i-h700-anbernic-rg40xx-h.dtb" "$$boot/"; \
	cp "$(BINARIES_DIR)/sun50i-h700-anbernic-rg40xx-h-v2-panel.dtb" "$$boot/"; \
	$(HOST_DIR)/bin/dtc -@ -I dts -O dtb \
		-o "$(@D)/sun50i-h700-anbernic-rg35xx-2024-ddr3.dtbo" \
		"$(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-uboot-h700/sun50i-h700-anbernic-rg35xx-2024-ddr3.dts"; \
	cp "$$boot/sun50i-h700-anbernic-rg40xx-h.dtb" \
		"$$boot/sun50i-h700-anbernic-rg40xx-h-pe6-high-lpddr4.dtb"; \
	$(HOST_DIR)/bin/fdtoverlay -i "$$boot/sun50i-h700-anbernic-rg40xx-h.dtb" \
		-o "$$boot/sun50i-h700-anbernic-rg40xx-h-pe6-high-lpddr3.dtb" \
		"$(@D)/sun50i-h700-anbernic-rg35xx-2024-ddr3.dtbo"; \
	cp "$$boot/sun50i-h700-anbernic-rg40xx-h-v2-panel.dtb" \
		"$$boot/sun50i-h700-anbernic-rg40xx-h-pe6-low-lpddr4.dtb"; \
	$(HOST_DIR)/bin/fdtoverlay -i "$$boot/sun50i-h700-anbernic-rg40xx-h-v2-panel.dtb" \
		-o "$$boot/sun50i-h700-anbernic-rg40xx-h-pe6-low-lpddr3.dtb" \
		"$(@D)/sun50i-h700-anbernic-rg35xx-2024-ddr3.dtbo"; \
	printf '%s\\n' \
		'DEFAULT nexus' \
		'TIMEOUT 1' \
		'MENU TITLE NEXUS OS' \
		'LABEL nexus' \
		'  MENU LABEL NEXUS OS (automatic panel and DRAM detection)' \
		'  LINUX /boot/Image' \
		'  FDT /boot/sun50i-h700-anbernic-rg40xx-h-pe6-$${panel_pe6_or_high}-$${memory_type}.dtb' \
		'  APPEND root=/dev/mmcblk0p$${pp_slot} rootwait rw console=ttyS0,115200 loglevel=4 $${pp_bc} nexus_panel=$${panel_boot} nexus_dram=$${memory_type}' \
		> "$$boot/extlinux/extlinux.conf"; \
	cp "$$boot"/sun50i-h700-anbernic-rg40xx-h-pe6-*.dtb "$(BINARIES_DIR)/"; \
	cp "$$boot/extlinux/extlinux.conf" "$(BINARIES_DIR)/nexus-extlinux.conf"
endef

$(eval $(generic-package))
