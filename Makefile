.PHONY: help validate host-check config-info build-rootfs build

help:
	@echo "Narzędzia deweloperskie NEXUS OS"
	@echo "  make validate      Sprawdź strukturę repozytorium, składnię skryptów i katalog źródeł"
	@echo "  make host-check    Sprawdź podstawowe narzędzia komputera"
	@echo "  make config-info   Pokaż główną konfigurację Buildroot"
	@echo "  make build-rootfs  Zbuduj jądro, system plików, U-Boot i testowe obrazy karty SD"
	@echo "  make build         Skrót polecenia build-rootfs"

validate:
	sh ./scripts/validate-tree.sh
	python3 ./scripts/validate-repositories.py
	python3 ./scripts/test-nexus-rgb-backend.py

host-check:
	sh ./scripts/check-host.sh

config-info:
	@echo "Główna konfiguracja Buildroot: external/configs/nexus_rg40xx_h_defconfig"
	@echo "Obrazy wynikowe są eksperymentalne i nie zostały sprawdzone na sprzęcie."

build-rootfs:
	bash ./scripts/build-rootfs.sh

build: build-rootfs
