.PHONY: help validate host-check config-info

help:
	@echo "NEXUS OS development helpers"
	@echo "  make validate    Validate repository structure"
	@echo "  make host-check  Check basic host tools"
	@echo "  make config-info Show preliminary defconfig"

validate:
	./scripts/validate-tree.sh

host-check:
	./scripts/check-host.sh

config-info:
	@echo "Preliminary config: configs/nexus_rg40xx_h_defconfig"
	@echo "Not yet a bootable device configuration."
