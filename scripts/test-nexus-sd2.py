#!/usr/bin/env python3
"""Exercise second-SD discovery with mocked mount/umount commands."""
import os
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "external/package/nexus-base/nexus-sd2"

def run(env, command):
    return subprocess.run(["sh", str(SCRIPT), command], env=env, text=True,
                          stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=False)

def main():
    with tempfile.TemporaryDirectory(prefix="nexus-sd2-test-") as tmp:
        root = Path(tmp)
        dev, mountpoint, bin_dir = root / "dev", root / "mnt", root / "bin"
        dev.mkdir(); bin_dir.mkdir()
        proc_mounts = root / "mounts"
        proc_mounts.write_text("")
        for number in (1, 3):
            (dev / f"mmcblk1p{number}").write_text("fake block device")

        mount = bin_dir / "mount"
        mount.write_text(r'''#!/bin/sh
[ "$1" = "-t" ] || exit 2
fstype="$2"
[ "$fstype" = "ext4" ] || exit 1
[ "$3" = "-o" ] || exit 2
opts="$4"
device="$5"
target="$6"
case "$opts" in ro,nosuid,nodev,noexec,noload) ;; *) exit 3 ;; esac
source="$device.content"
[ -d "$source" ] || exit 1
[ -d "$target" ] && rmdir "$target"
rm -f "$target"
ln -s "$source" "$target"
printf '%s %s %s ro 0 0\n' "$device" "$target" "$fstype" >>"$NEXUS_SD2_PROC_MOUNTS"
''')
        umount = bin_dir / "umount"
        umount.write_text(r'''#!/bin/sh
target="$1"
source="$(awk -v mp="$target" '$2 == mp { print $1; exit }' "$NEXUS_SD2_PROC_MOUNTS")"
[ -n "$source" ] || exit 1
grep -v " $target " "$NEXUS_SD2_PROC_MOUNTS" >"$NEXUS_SD2_PROC_MOUNTS.tmp"
mv "$NEXUS_SD2_PROC_MOUNTS.tmp" "$NEXUS_SD2_PROC_MOUNTS"
rm -f "$target"
mkdir -p "$target"
''')
        mount.chmod(0o755); umount.chmod(0o755)
        (Path(str(dev / "mmcblk1p3") + ".content") / "Roms" / "gba").mkdir(parents=True)
        env = os.environ.copy()
        env.update({
            "NEXUS_SD2_DEVICE_PREFIX": str(dev / "mmcblk1p"),
            "NEXUS_SD2_MOUNT_POINT": str(mountpoint),
            "NEXUS_SD2_PROC_MOUNTS": str(proc_mounts),
            "NEXUS_SD2_MOUNT_BIN": str(mount),
            "NEXUS_SD2_UMOUNT_BIN": str(umount),
            "NEXUS_SD2_TEST_MODE": "1",
        })
        result = run(env, "scan")
        if result.returncode or "mmcblk1p3" not in result.stdout or "read-only" not in result.stdout:
            raise SystemExit(f"SD2 did not discover the games partition: {result.stdout} {result.stderr}")
        if not mountpoint.is_symlink() or not (mountpoint / "Roms").is_dir():
            raise SystemExit("SD2 test mount does not expose the expected ROM tree")
        status = run(env, "status")
        if "mounted=" not in status.stdout or "mmcblk1p3" not in status.stdout:
            raise SystemExit("SD2 status does not report the mounted card")
        stopped = run(env, "stop")
        if stopped.returncode or mountpoint.is_symlink():
            raise SystemExit("SD2 stop did not unmount the test card")

        # An unrecognized card is unmounted and never left in the ROM path.
        (Path(str(dev / "mmcblk1p3") + ".content")).rename(root / "unused-card")
        (Path(str(dev / "mmcblk1p1") + ".content")).mkdir()
        result = run(env, "scan")
        if result.returncode or "no supported ROM folder" not in result.stdout:
            raise SystemExit("SD2 accepted a card without a recognized ROM directory")
        if mountpoint.is_symlink():
            raise SystemExit("SD2 left an unrecognized partition mounted")
    print("NEXUS SD2: read-only discovery, status and safe unmount tests passed.")

if __name__ == "__main__":
    main()
