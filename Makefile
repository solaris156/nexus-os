.PHONY: help validate host-check config-info build-rootfs build

help:
	@echo "NEXUS OS development helpers"
	@echo "  make validate      Validate repository structure, shell syntax and source catalog"
	@echo "  make host-check    Check basic host tools"
	@echo "  make config-info   Show the canonical Buildroot defconfig"
	@echo "  make build-rootfs  Build kernel, rootfs, U-Boot and candidate SD images"
	@echo "  make build         Alias for build-rootfs"

validate:
	sh ./scripts/validate-tree.sh
	python3 ./scripts/validate-repositories.py

host-check:
	sh ./scripts/check-host.sh

config-info:
	@echo "Canonical Buildroot defconfig: external/configs/nexus_rg40xx_h_defconfig"
	@echo "The output images are experimental and not hardware-validated."

build-rootfs:
	bash ./scripts/build-rootfs.sh

build: build-rootfs
