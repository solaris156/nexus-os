################################################################################
#
# nexus-uboot-h700
#
################################################################################

NEXUS_UBOOT_H700_VERSION = 2026.01
NEXUS_UBOOT_H700_SITE = https://ftp.denx.de/pub/u-boot
NEXUS_UBOOT_H700_SOURCE = u-boot-$(NEXUS_UBOOT_H700_VERSION).tar.bz2
NEXUS_UBOOT_H700_LICENSE = GPL-2.0+
NEXUS_UBOOT_H700_LICENSE_FILES = Licenses/README
NEXUS_UBOOT_H700_INSTALL_IMAGES = YES

# Arm Trusted Firmware
NEXUS_UBOOT_H700_TFA_VERSION = lts-v2.14.3
NEXUS_UBOOT_H700_EXTRA_DOWNLOADS = \
    https://github.com/ARM-software/arm-trusted-firmware/archive/refs/tags/$(NEXUS_UBOOT_H700_TFA_VERSION).tar.gz

# SRAM stub BL31 runs for PSCI SYSTEM_SUSPEND, built from this U-Boot's DRAM driver
NEXUS_UBOOT_H700_STUB_VERSION = 712653d11230b2450061ddb8e25f31e072da7a48
NEXUS_UBOOT_H700_EXTRA_DOWNLOADS += \
    https://github.com/Jacob-Matthew-Cook/h700-suspend-stub/archive/$(NEXUS_UBOOT_H700_STUB_VERSION).tar.gz

NEXUS_UBOOT_H700_DEPENDENCIES = host-pkgconf host-openssl host-bison host-flex \
    host-python-setuptools host-dtc host-swig host-gnutls host-python-pyelftools

# Extract Arm Trusted Firmware
define NEXUS_UBOOT_H700_EXTRACT_TFA
	mkdir -p $(@D)/tf-a
	$(TAR) -xf $(NEXUS_UBOOT_H700_DL_DIR)/$(NEXUS_UBOOT_H700_TFA_VERSION).tar.gz \
		-C $(@D)/tf-a --strip-components=1
	patch -d $(@D)/tf-a -p1 < $(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-uboot-h700/tf-a/0002-allwinner-h616-psci-system-suspend.patch
	mkdir -p $(@D)/suspend-stub
	$(TAR) -xf $(NEXUS_UBOOT_H700_DL_DIR)/$(NEXUS_UBOOT_H700_STUB_VERSION).tar.gz \
		-C $(@D)/suspend-stub --strip-components=1
endef

define NEXUS_UBOOT_H700_COPY_DEFCONFIGS
	cp -f $(NEXUS_UBOOT_H700_PKGDIR)/anbernic_rg35xx_h700_lpddr3_defconfig \
	    $(@D)/configs/anbernic_rg35xx_h700_lpddr3_defconfig
	cp -f $(NEXUS_UBOOT_H700_PKGDIR)/anbernic_rg35xx_h700_lpddr4_defconfig \
	    $(@D)/configs/anbernic_rg35xx_h700_lpddr4_defconfig
endef

NEXUS_UBOOT_H700_POST_EXTRACT_HOOKS += NEXUS_UBOOT_H700_EXTRACT_TFA
NEXUS_UBOOT_H700_POST_EXTRACT_HOOKS += NEXUS_UBOOT_H700_COPY_DEFCONFIGS

# H700 belongs to the sun50i_h616 family
NEXUS_UBOOT_H700_TFA_PLAT = sun50i_h616
NEXUS_UBOOT_H700_BL31 = $(@D)/tf-a/build/$(NEXUS_UBOOT_H700_TFA_PLAT)/release/bl31.bin
NEXUS_UBOOT_H700_STUB_DIR = $(@D)/suspend-stub

NEXUS_UBOOT_H700_MAKE_OPTS = \
	CROSS_COMPILE="$(TARGET_CROSS)" \
	HOSTCFLAGS="$(HOST_CFLAGS)" \
	HOSTLDFLAGS="$(HOST_LDFLAGS)" \
	BL31=$(NEXUS_UBOOT_H700_BL31) \
	SCP=/dev/null

NEXUS_UBOOT_H700_BOARDS = anbernic_rg35xx_h700:anbernic_rg35xx_h700_lpddr4_defconfig

define NEXUS_UBOOT_H700_BUILD_CMDS
	# Build both suspend stubs so TF-A can restore the DRAM type detected by SPL.
	for dram in lpddr4 lpddr3; do \
		mkdir -p $(NEXUS_UBOOT_H700_STUB_DIR)/build-$${dram} && \
		$(TARGET_MAKE_ENV) $(MAKE) -C $(NEXUS_UBOOT_H700_STUB_DIR)/build-$${dram} \
			-f $(NEXUS_UBOOT_H700_STUB_DIR)/Makefile \
			SRC_DIR=$(NEXUS_UBOOT_H700_STUB_DIR) \
			UBOOT_DIR=$(@D) \
			ATF_DIR=$(@D)/tf-a \
			DEFCONFIG=$(@D)/configs/anbernic_rg35xx_h700_$${dram}_defconfig \
			OUT=suspend_stub_$${dram}.bin \
			CROSS_COMPILE="$(TARGET_CROSS)" || exit 1; \
	done

	# Build TF-A with both DRAM-specific suspend stubs.
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D)/tf-a \
		CROSS_COMPILE="$(TARGET_CROSS)" \
		PLAT=$(NEXUS_UBOOT_H700_TFA_PLAT) \
		SUNXI_SYSTEM_SUSPEND=1 \
		SUNXI_SUSPEND_STUB=$(NEXUS_UBOOT_H700_STUB_DIR)/suspend_stub_lpddr4.bin \
		SUNXI_SUSPEND_STUB2=$(NEXUS_UBOOT_H700_STUB_DIR)/suspend_stub_lpddr3.bin \
		bl31

	# One universal SPL: identify LPDDR3/LPDDR4 before DRAM training and expose the result to extlinux.
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) $(NEXUS_UBOOT_H700_MAKE_OPTS) mrproper
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) $(NEXUS_UBOOT_H700_MAKE_OPTS) anbernic_rg35xx_h700_lpddr4_defconfig
	$(@D)/scripts/kconfig/merge_config.sh -m -O $(@D) $(@D)/.config $(BR2_EXTERNAL_NEXUS_PATH)/package/nexus-uboot-h700/nexus-h700.fragment
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) $(NEXUS_UBOOT_H700_MAKE_OPTS) olddefconfig
	@for option in CONFIG_BOOTSTAGE=y CONFIG_SPL_BOOTSTAGE=y CONFIG_BOOTSTAGE_FDT=y CONFIG_BOOTSTAGE_STASH=y CONFIG_BOOTSTAGE_STASH_ADDR=0x4fb00000 CONFIG_BOOTSTAGE_STASH_SIZE=0x1000; do \\
		grep -qx "$$option" $(@D)/.config || { echo "Missing required PaperPlane bootstage option: $$option" >&2; exit 1; }; \\
	done
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) $(NEXUS_UBOOT_H700_MAKE_OPTS)
	mkdir -p $(@D)/staging/anbernic_rg35xx_h700
	cp -v $(@D)/u-boot-sunxi-with-spl.bin $(@D)/staging/anbernic_rg35xx_h700/

	# Compile the DDR3 overlay used with the LPDDR3 Device Trees.
	$(HOST_DIR)/bin/dtc -@ -I dts -O dtb \
		-o $(@D)/sun50i-h700-anbernic-rg35xx-2024-ddr3.dtbo \
		$(NEXUS_UBOOT_H700_PKGDIR)/sun50i-h700-anbernic-rg35xx-2024-ddr3.dts

	$(@D)/tools/mkimage -C none -A arm64 -T script \
		-d $(NEXUS_UBOOT_H700_PKGDIR)/boot.cmd $(@D)/boot.scr
endef

define NEXUS_UBOOT_H700_INSTALL_IMAGES_CMDS
	for pair in $(NEXUS_UBOOT_H700_BOARDS); do \
		board=$${pair%%:*}; \
		mkdir -p $(BINARIES_DIR)/$${board}; \
		cp -v $(@D)/staging/$${board}/u-boot-sunxi-with-spl.bin \
			$(BINARIES_DIR)/$${board}/u-boot-sunxi-with-spl.bin; \
	done
	cp -v $(@D)/sun50i-h700-anbernic-rg35xx-2024-ddr3.dtbo $(BINARIES_DIR)/
	cp -v $(@D)/boot.scr $(BINARIES_DIR)/
endef

$(eval $(generic-package))
