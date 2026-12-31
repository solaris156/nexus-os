#!/usr/bin/env python3
"""Verify the complete pinned RetroArch patch stack exactly as Buildroot applies it."""
from __future__ import annotations

import hashlib
import re
import subprocess
import tarfile
import tempfile
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = ROOT / "external/package/nexus-retroarch"
MAKEFILE = PACKAGE / "nexus-retroarch.mk"
HASHFILE = PACKAGE / "nexus-retroarch.hash"


def fail(message: str) -> None:
    raise SystemExit(f"ERROR: {message}")


version_match = re.search(
    r"^NEXUS_RETROARCH_VERSION\s*=\s*([0-9a-f]{40})\s*$",
    MAKEFILE.read_text(encoding="utf-8"),
    re.MULTILINE,
)
if not version_match:
    fail("cannot read the pinned RetroArch commit from nexus-retroarch.mk")
version = version_match.group(1)

hash_match = re.search(
    rf"^sha256\s+([0-9a-f]{{64}})\s+nexus-retroarch-{version}\.tar\.gz\s*$",
    HASHFILE.read_text(encoding="utf-8"),
    re.MULTILINE,
)
if not hash_match:
    fail("source archive hash does not match the pinned commit and archive name")
expected_sha256 = hash_match.group(1)

patches = sorted(PACKAGE.glob("[0-9][0-9][0-9]-*.patch"))
if not patches:
    fail("no numbered RetroArch patches found")

url = f"https://codeload.github.com/libretro/RetroArch/tar.gz/{version}"
print(f"Downloading pinned RetroArch source: {version}", flush=True)

with tempfile.TemporaryDirectory(prefix="nexus-retroarch-preflight-") as temp_name:
    temp = Path(temp_name)
    archive_path = temp / f"nexus-retroarch-{version}.tar.gz"
    digest = hashlib.sha256()
    request = urllib.request.Request(url, headers={"User-Agent": "NEXUS-RetroArch-Patch-Preflight"})
    with urllib.request.urlopen(request, timeout=90) as response, archive_path.open("wb") as output:
        while chunk := response.read(1024 * 1024):
            digest.update(chunk)
            output.write(chunk)

    actual_sha256 = digest.hexdigest()
    if actual_sha256 != expected_sha256:
        fail(f"source archive SHA256 mismatch: expected {expected_sha256}, got {actual_sha256}")

    extract_dir = temp / "source"
    extract_dir.mkdir()
    with tarfile.open(archive_path, "r:gz") as archive:
        archive.extractall(extract_dir, filter="data")

    source_candidates = [
        path for path in extract_dir.iterdir()
        if path.is_dir() and (path / "input/drivers_joypad/udev_joypad.c").is_file()
    ]
    if len(source_candidates) != 1:
        fail(f"expected one RetroArch source directory, found {len(source_candidates)}")
    source_dir = source_candidates[0]

    print(f"Verified source SHA256. Applying {len(patches)} patches in Buildroot order.", flush=True)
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
            print(result.stdout)
            fail(f"patch failed: {patch_file.name}")
        if result.stdout.strip():
            print(result.stdout.rstrip(), flush=True)

print(f"PASS: all {len(patches)} numbered RetroArch patches apply cleanly to {version}.")
