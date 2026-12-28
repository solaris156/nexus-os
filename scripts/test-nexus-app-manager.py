#!/usr/bin/env python3
"""Offline regression tests for package safety, same-filesystem staging and partial repo failures."""

import hashlib
import importlib.util
from importlib.machinery import SourceFileLoader
import io
import json
import os
import tempfile
import tarfile
import unittest
from contextlib import redirect_stdout, redirect_stderr
from unittest.mock import patch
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
        APP.download_to_file = lambda url, destination, limit: destination.write_bytes(archive_path.read_bytes())
        try:
            repo = {"id": "test", "name": "Test repo"}
            record = {
                "id": "test-app", "name": "Test App", "version": "1.0.0",
                "arch": "aarch64", "description": "test",
                "url": "https://example.org/test.nexus", "sha256": digest,
                "entrypoint": "bin/test-app"
            }
            with patch.object(APP.tempfile, "TemporaryDirectory", wraps=APP.tempfile.TemporaryDirectory) as tempdir:
                APP.install_package(repo, record)
                self.assertEqual(tempdir.call_args.kwargs.get("dir"), str(APP.apps_dir()))
        finally:
            APP.download_to_file = original_download

        installed = APP.apps_dir() / "test-app"
        self.assertTrue((installed / "bin/test-app").is_file())
        self.assertTrue((installed / ".nexus-manifest.json").is_file())
        APP.cmd_remove(type("Args", (), {"id": "test-app"})())
        self.assertFalse(installed.exists())

    def test_repo_refresh_continues_after_bad_repository(self):
        repos = [
            {"id": "first", "name": "First", "enabled": True},
            {"id": "broken", "name": "Broken", "enabled": True},
            {"id": "last", "name": "Last", "enabled": True},
        ]
        calls = []

        def fake_load_index(repo):
            calls.append(repo["id"])
            if repo["id"] == "broken":
                raise APP.AppError("offline")
            return [{"id": repo["id"]}]

        args = type("Args", (), {"repo_action": "refresh"})()
        with patch.object(APP, "load_repos", return_value=repos), patch.object(APP, "load_index", side_effect=fake_load_index):
            with redirect_stdout(io.StringIO()), redirect_stderr(io.StringIO()):
                result = APP.cmd_repo(args)

        self.assertEqual(calls, ["first", "broken", "last"])
        self.assertEqual(result, 1)

    def test_rejects_overlong_package_name_and_version(self):
        record = {
            "id": "test-app", "name": "N" * (APP.MAX_PACKAGE_NAME + 1), "version": "1.0",
            "arch": "aarch64", "description": "test", "url": "https://example.org/test.nexus",
            "sha256": "a" * 64, "entrypoint": "bin/test"
        }
        with self.assertRaises(APP.AppError):
            APP.validate_package_record(record)

    def test_refuses_unmounted_default_userdata(self):
        old_root = os.environ.pop("NEXUS_DATA_ROOT", None)
        try:
            with patch.object(APP.os.path, "ismount", return_value=False):
                with self.assertRaises(APP.AppError):
                    APP.ensure_state()
        finally:
            if old_root is not None:
                os.environ["NEXUS_DATA_ROOT"] = old_root

    def test_rejects_symlink_data_root(self):
        with tempfile.TemporaryDirectory() as temp:
            target = Path(temp) / "target"
            target.mkdir()
            link = Path(temp) / "link"
            link.symlink_to(target, target_is_directory=True)
            old_root = os.environ.get("NEXUS_DATA_ROOT")
            os.environ["NEXUS_DATA_ROOT"] = str(link)
            try:
                with self.assertRaises(APP.AppError):
                    APP.ensure_state()
            finally:
                if old_root is None:
                    os.environ.pop("NEXUS_DATA_ROOT", None)
                else:
                    os.environ["NEXUS_DATA_ROOT"] = old_root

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
