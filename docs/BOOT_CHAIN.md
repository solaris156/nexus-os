# Boot chain investigation

The boot chain is device-specific and must be established before producing an
image. Do not assume a generic Allwinner image will boot this handheld.

Investigate and document:
- Boot ROM expectations and boot media order.
- SPL/U-Boot or vendor bootloader arrangement.
- Partition table, offsets, filesystem types and labels.
- Kernel image format, load addresses and boot arguments.
- DTB selection and overlays, if any.
- Initramfs usage and root filesystem location.
- Recovery path and safe image-writing method.

Keep bootloader, kernel, DTB and firmware from a compatible software stack.
No internal flashing is planned. Use a separate microSD and retain a verified
stock recovery card.
