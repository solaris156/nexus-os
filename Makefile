.PHONY: help validate host-check config-info build-rootfs

help:
	@echo "NEXUS OS development helpers"
	@echo "  make validate    Validate repository structure"
	@echo "  make host-check  Check basic host tools"
	@echo "  make config-info Show preliminary defconfig"
	@echo "  make build-rootfs Build the rootfs-only development target"

validate:
	sh ./scripts/validate-tree.sh

host-check:
	sh ./scripts/check-host.sh

config-info:
	@echo "Canonical Buildroot defconfig: external/configs/nexus_rg40xx_h_defconfig"
	@echo "This configuration creates rootfs artifacts only, not a bootable image."

build-rootfs:
	bash ./scripts/build-rootfs.sh
