#!/usr/bin/env python3
"""Build a .nexus tar.gz package and print its NEXUS index record."""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import tarfile
from pathlib import Path, PurePosixPath

ID_RE = re.compile(r"^[a-z0-9][a-z0-9._-]{0,63}$")


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def safe_rel(path: str) -> PurePosixPath:
    rel = PurePosixPath(path)
    if rel.is_absolute() or not rel.parts or any(part in ("", ".", "..") for part in rel.parts):
        raise SystemExit(f"Unsafe relative path: {path}")
    if "\\" in path or ":" in path:
        raise SystemExit(f"Invalid relative path: {path}")
    return rel


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--id", required=True)
    parser.add_argument("--name", required=True)
    parser.add_argument("--version", required=True)
    parser.add_argument("--description", required=True)
    parser.add_argument("--arch", choices=("aarch64", "all"), default="aarch64")
    parser.add_argument("--entrypoint", required=True)
    parser.add_argument("--payload-dir", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--url", required=True, help="Final HTTPS download URL for the package")
    parser.add_argument("--categories", default="", help="Comma-separated categories")
    args = parser.parse_args()

    if not ID_RE.fullmatch(args.id):
        parser.error("--id must be lowercase kebab-case or dotted identifier")
    if not args.url.startswith("https://"):
        parser.error("--url must use HTTPS")
    payload_root = args.payload_dir.resolve(strict=True)
    if not payload_root.is_dir():
        parser.error("--payload-dir must be a directory")
    entry = safe_rel(args.entrypoint)
    entry_file = payload_root.joinpath(*entry.parts)
    if not entry_file.is_file() or entry_file.is_symlink():
        parser.error("entrypoint must be a regular file inside payload-dir")

    files = {}
    file_paths = []
    for path in sorted(payload_root.rglob("*")):
        if path.is_symlink():
            parser.error(f"symbolic links are not allowed: {path}")
        if path.is_file():
            rel = path.relative_to(payload_root).as_posix()
            safe_rel(rel)
            files[rel] = sha256(path)
            file_paths.append((path, rel))
    if not files:
        parser.error("payload directory is empty")
    if args.entrypoint not in files:
        parser.error("entrypoint is not in the payload file list")

    manifest = {
        "id": args.id,
        "name": args.name,
        "version": args.version,
        "entrypoint": args.entrypoint,
        "files": files,
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    with tarfile.open(args.output, "w:gz", compresslevel=6) as archive:
        manifest_bytes = (json.dumps(manifest, ensure_ascii=False, indent=2) + "\n").encode()
        import io
        info = tarfile.TarInfo("manifest.json")
        info.size = len(manifest_bytes)
        info.mode = 0o644
        archive.addfile(info, io.BytesIO(manifest_bytes))
        for path, rel in file_paths:
            info = archive.gettarinfo(str(path), arcname=f"payload/{rel}")
            if info.isfile():
                with path.open("rb") as stream:
                    archive.addfile(info, stream)

    record = {
        "id": args.id,
        "name": args.name,
        "version": args.version,
        "arch": args.arch,
        "description": args.description,
        "url": args.url,
        "sha256": sha256(args.output),
        "entrypoint": args.entrypoint,
    }
    if args.categories:
        record["categories"] = [part.strip() for part in args.categories.split(",") if part.strip()]
    print(json.dumps(record, ensure_ascii=False, indent=2))
    print(f"\nCreated: {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
