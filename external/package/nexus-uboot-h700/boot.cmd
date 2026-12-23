# NEXUS OS H700 boot script.
# The selected h700_model must match the installed LCD panel revision.
setenv h700_model rg40xx-h
setenv h700_dram lpddr4
if load ${devtype} ${devnum}:${distro_bootpart} ${ramdisk_addr_r} nexus-boot.conf; then
	env import -t -r ${ramdisk_addr_r} ${filesize} h700_model h700_dram
fi

setenv nexus_dtb boot/sun50i-h700-anbernic-${h700_model}.dtb
if test ! -e ${devtype} ${devnum}:${distro_bootpart} ${nexus_dtb}; then
	echo "Missing DTB for h700_model=${h700_model}"
	echo "Use rg40xx-h or rg40xx-h-v2-panel in nexus-boot.conf"
	reset
fi

load ${devtype} ${devnum}:${distro_bootpart} ${fdt_addr_r} ${nexus_dtb}
fdt addr ${fdt_addr_r}
fdt resize 8192

# The DDR3 overlay is applied only to the LPDDR3 image.
if test "${h700_dram}" = "lpddr3"; then
	if load ${devtype} ${devnum}:${distro_bootpart} ${fdtoverlay_addr_r} boot/sun50i-h700-anbernic-rg35xx-2024-ddr3.dtbo; then
		fdt apply ${fdtoverlay_addr_r}
	else
		echo "Missing DDR3 device-tree overlay"
		reset
	fi
fi

load ${devtype} ${devnum}:${distro_bootpart} ${kernel_addr_r} boot/Image
setenv bootargs "root=LABEL=NEXUSROOT rootwait rw console=ttyS0,115200 loglevel=4"
booti ${kernel_addr_r} - ${fdt_addr_r}
