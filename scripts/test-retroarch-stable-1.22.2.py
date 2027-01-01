#!/usr/bin/env python3
"""Preflight the NEXUS RetroArch patch stack against the latest stable release."""
from __future__ import annotations

import hashlib
import subprocess
import tarfile
import tempfile
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = ROOT / "external/package/nexus-retroarch"
VERSION = "69a4f0ea1e8aaf442ae4858f2e7f2b31a1776576"
TAG = "v1.22.2"
URL = f"https://codeload.github.com/libretro/RetroArch/tar.gz/{VERSION}"


def fail(message: str) -> None:
    raise SystemExit(f"ERROR: {message}")


patches = sorted(PACKAGE.glob("[0-9][0-9][0-9]-*.patch"))
if len(patches) != 26:
    fail(f"expected 26 active numbered patches (coreinfos, libgo2, early-modeset and keyboard/mouse sorting patches are deferred), found {len(patches)}")

print(f"Downloading official stable RetroArch {TAG} ({VERSION})", flush=True)
with tempfile.TemporaryDirectory(prefix="nexus-retroarch-1.22.2-") as temp_name:
    temp = Path(temp_name)
    archive_path = temp / f"retroarch-{TAG}.tar.gz"
    digest = hashlib.sha256()
    request = urllib.request.Request(
        URL, headers={"User-Agent": "NEXUS-RetroArch-Stable-Preflight"}
    )
    with urllib.request.urlopen(request, timeout=120) as response, archive_path.open("wb") as output:
        while chunk := response.read(1024 * 1024):
            digest.update(chunk)
            output.write(chunk)

    print(f"SOURCE_SHA256={digest.hexdigest()}", flush=True)
    extract_dir = temp / "source"
    extract_dir.mkdir()
    with tarfile.open(archive_path, "r:gz") as archive:
        archive.extractall(extract_dir, filter="data")

    candidates = [
        path for path in extract_dir.iterdir()
        if path.is_dir() and (path / "input/drivers_joypad/udev_joypad.c").is_file()
    ]
    if len(candidates) != 1:
        fail(f"expected one RetroArch source directory, found {len(candidates)}")
    source_dir = candidates[0]

    print(f"Applying {len(patches)} active NEXUS patches in Buildroot order.", flush=True)
    for index, patch_file in enumerate(patches, start=1):
        print(f"[{index:02d}/{len(patches):02d}] {patch_file.name}", flush=True)
        result = subprocess.run(
            ["patch", "--batch", "--forward", "--fuzz=0", "-p1", "-i", str(patch_file)],
            cwd=source_dir,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
        )
        if result.returncode:
            print(result.stdout, flush=True)
            fail(f"patch failed against {TAG}: {patch_file.name}")
        if result.stdout.strip():
            print(result.stdout.rstrip(), flush=True)

print(f"PASS: all {len(patches)} active NEXUS patches apply cleanly to RetroArch {TAG}.")
