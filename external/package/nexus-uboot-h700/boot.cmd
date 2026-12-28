# NEXUS OS universal H700 boot script. The main boot policy is also
# compiled into U-Boot's CONFIG_BOOTCOMMAND; this script is a recovery path.
ppslot select mmc 0
if sysboot mmc 0:${pp_slot} any ${scriptaddr} /boot/extlinux/extlinux.conf; then
    echo "NEXUS: kernel returned; trying the known-good slot"
    if ppslot other; then
        sysboot mmc 0:${pp_slot} any ${scriptaddr} /boot/extlinux/extlinux.conf
    fi
fi
run distro_bootcmd
