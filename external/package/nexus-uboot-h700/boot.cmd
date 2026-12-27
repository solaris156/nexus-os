# NEXUS OS H700 boot script.
# h700_model selects the LCD panel DTB; h700_dram selects the DRAM boot image.
setenv h700_model rg40xx-h
setenv h700_dram lpddr4
if load ${devtype} ${devnum}:${distro_bootpart} ${ramdisk_addr_r} nexus-boot.conf; then
	env import -t -r ${ramdisk_addr_r} ${filesize} h700_model h700_dram
fi

if test "${h700_model}" != "rg40xx-h"; then
	if test "${h700_model}" != "rg40xx-h-v2-panel"; then
		echo "Unsupported panel variant: ${h700_model}"
		reset
	fi
fi
if test "${h700_dram}" != "lpddr3"; then
	if test "${h700_dram}" != "lpddr4"; then
		echo "Unsupported DRAM variant: ${h700_dram}"
		reset
	fi
fi

setenv nexus_dtb sun50i-h700-anbernic-${h700_model}.dtb
if test ! -e ${devtype} ${devnum}:${distro_bootpart} ${nexus_dtb}; then
	echo "Missing DTB: ${nexus_dtb}"
	reset
fi

load ${devtype} ${devnum}:${distro_bootpart} ${fdt_addr_r} ${nexus_dtb}
fdt addr ${fdt_addr_r}
fdt resize 8192

# The DDR3 overlay is applied only to the LPDDR3 bootloader/image variant.
if test "${h700_dram}" = "lpddr3"; then
	if load ${devtype} ${devnum}:${distro_bootpart} ${fdtoverlay_addr_r} sun50i-h700-anbernic-rg35xx-2024-ddr3.dtbo; then
		fdt apply ${fdtoverlay_addr_r}
	else
		echo "Missing DDR3 device-tree overlay"
		reset
	fi
fi

load ${devtype} ${devnum}:${distro_bootpart} ${kernel_addr_r} Image
setenv bootargs "root=/dev/mmcblk0p2 rootwait rw console=ttyS0,115200 loglevel=4"
booti ${kernel_addr_r} - ${fdt_addr_r}
