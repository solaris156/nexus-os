#!/usr/bin/env python3
"""Offline tests for the NEXUS App Manager package format and safety checks."""

import hashlib
import importlib.util
from importlib.machinery import SourceFileLoader
import io
import json
import os
import tempfile
import tarfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / "external/package/nexus-app-manager/src/nexus-apps"
LOADER = SourceFileLoader("nexus_apps", str(SCRIPT))
SPEC = importlib.util.spec_from_loader("nexus_apps", LOADER)
APP = importlib.util.module_from_spec(SPEC)
LOADER.exec_module(APP)


class AppManagerTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.old_root = os.environ.get("NEXUS_DATA_ROOT")
        os.environ["NEXUS_DATA_ROOT"] = self.temp.name
        APP.ensure_state()

    def tearDown(self):
        if self.old_root is None:
            os.environ.pop("NEXUS_DATA_ROOT", None)
        else:
            os.environ["NEXUS_DATA_ROOT"] = self.old_root
        self.temp.cleanup()

    def test_https_only(self):
        self.assertEqual(APP.require_https("https://example.org/index.json"), "https://example.org/index.json")
        with self.assertRaises(APP.AppError):
            APP.require_https("http://example.org/index.json")

    def test_rejects_path_traversal(self):
        for value in ("../escape", "/absolute", "a/../../b", "C:/windows"):
            with self.subTest(value=value), self.assertRaises(APP.AppError):
                APP.safe_relative(value)

    def test_rejects_wrong_architecture(self):
        record = {
            "id": "test-app", "name": "Test", "version": "1.0", "arch": "x86_64",
            "description": "test", "url": "https://example.org/test.nexus",
            "sha256": "a" * 64, "entrypoint": "bin/test"
        }
        with self.assertRaises(APP.AppError):
            APP.validate_package_record(record)

    def test_install_and_remove_package(self):
        executable = b"#!/bin/sh\necho NEXUS-TEST\n"
        manifest = {
            "id": "test-app",
            "name": "Test App",
            "version": "1.0.0",
            "entrypoint": "bin/test-app",
            "files": {"bin/test-app": hashlib.sha256(executable).hexdigest()}
        }
        archive_path = Path(self.temp.name) / "test.nexus"
        with tarfile.open(archive_path, "w:gz") as archive:
            info = tarfile.TarInfo("manifest.json")
            raw_manifest = json.dumps(manifest).encode()
            info.size = len(raw_manifest)
            archive.addfile(info, io.BytesIO(raw_manifest))
            info = tarfile.TarInfo("payload/bin/test-app")
            info.size = len(executable)
            info.mode = 0o755
            archive.addfile(info, io.BytesIO(executable))

        digest = APP.sha256_file(archive_path)
        original_download = APP.download_to_file
        original_replace = APP.os.replace
        staged_rename_sources = []

        def track_replace(source, destination):
            if Path(destination) == APP.apps_dir() / "test-app":
                staged_rename_sources.append(Path(source))
            return original_replace(source, destination)

        APP.download_to_file = lambda url, destination, limit: destination.write_bytes(archive_path.read_bytes())
        APP.os.replace = track_replace
        try:
            repo = {"id": "test", "name": "Test repo"}
            record = {
                "id": "test-app", "name": "Test App", "version": "1.0.0",
                "arch": "aarch64", "description": "test",
                "url": "https://example.org/test.nexus", "sha256": digest,
                "entrypoint": "bin/test-app"
            }
            APP.install_package(repo, record)
        finally:
            APP.download_to_file = original_download
            APP.os.replace = original_replace

        installed = APP.apps_dir() / "test-app"
        self.assertEqual(len(staged_rename_sources), 1)
        self.assertEqual(staged_rename_sources[0].parent.parent, APP.apps_dir())
        self.assertTrue((installed / "bin/test-app").is_file())
        self.assertTrue((installed / ".nexus-manifest.json").is_file())
        APP.cmd_remove(type("Args", (), {"id": "test-app"})())
        self.assertFalse(installed.exists())

    def test_rejects_archive_path_traversal(self):
        archive_path = Path(self.temp.name) / "bad.nexus"
        with tarfile.open(archive_path, "w:gz") as archive:
            info = tarfile.TarInfo("payload/../../escape")
            info.size = 1
            archive.addfile(info, io.BytesIO(b"x"))
        digest = APP.sha256_file(archive_path)
        original_download = APP.download_to_file
        APP.download_to_file = lambda url, destination, limit: destination.write_bytes(archive_path.read_bytes())
        try:
            repo = {"id": "test", "name": "Test repo"}
            record = {
                "id": "bad-app", "name": "Bad App", "version": "1.0.0",
                "arch": "aarch64", "description": "test",
                "url": "https://example.org/bad.nexus", "sha256": digest,
                "entrypoint": "bin/app"
            }
            with self.assertRaises(APP.AppError):
                APP.install_package(repo, record)
        finally:
            APP.download_to_file = original_download


if __name__ == "__main__":
    unittest.main(verbosity=2)
