# Stock OS Mod RetroArch import

NEXUS keeps the RetroArch executable untouched. The Stock OS Mod repository
contains the launcher script, not the compiled executable itself. Its script
starts:

`/mnt/vendor/deep/retro/retroarch`

The executable is shipped inside the RG40XX H Stock OS Mod image. It is not
vendored in this repository.

## Import

1. Download the 64-bit Stock OS Mod image for RG40XX H from the project release
   links: https://github.com/cbepx-me/Anbernic-H700-RG-xx-StockOS-Modification
2. Extract the image and mount its Linux system partition read-only.
3. Run from the NEXUS repository root:

   ```sh
   sudo scripts/import-stockos-retroarch.sh /mnt/stockos-rootfs external/package/nexus-retroarch/prebuilt
   ```

4. Review `retroarch.stockos.manifest`, especially the ELF shared-library
   dependencies. Do not copy Stock OS system libraries wholesale into NEXUS.
5. The prebuilt executable must be tested against NEXUS glibc, EGL/GLES, KMS/DRM,
   ALSA, udev and controller input before switching the Buildroot package from
   source-build to the imported binary.

The import script verifies AArch64 and records SHA-256 plus ELF DT_NEEDED.
It does not patch, strip, relink or otherwise modify the executable.

## Important status

The import helper is ready, but the Stock OS Mod image has not been supplied or
mounted in this build environment. Therefore the actual binary and its runtime
compatibility are not yet verified. The current source-build package remains
in place until the prebuilt binary and dependencies have been inspected.
