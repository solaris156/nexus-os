#!/usr/bin/env python3
"""Offline tests for NEXUS PortMaster adapter."""
import importlib.util
import os
import tempfile
import unittest
from importlib.machinery import SourceFileLoader
from pathlib import Path
from unittest.mock import patch

SCRIPT = Path(__file__).resolve().parents[1] / "external/package/nexus-app-manager/src/nexus-ports"
LOADER = SourceFileLoader("nexus_ports", str(SCRIPT))
SPEC = importlib.util.spec_from_loader("nexus_ports", LOADER)
APP = importlib.util.module_from_spec(SPEC)
LOADER.exec_module(APP)


class Tests(unittest.TestCase):
    def test_safe_names(self):
        for value in ("../bad", "/tmp/bad", "bad/name", "bad" + chr(92) + "name"):
            with self.assertRaises(APP.PortError):
                APP.safe_name(value)
        self.assertEqual(APP.safe_name("2048"), "2048")

    def test_backend_discovery(self):
        with tempfile.TemporaryDirectory() as temp:
            fake = Path(temp) / "harbourmaster"
            fake.write_text("#!/bin/sh\nexit 0\n", encoding="utf-8")
            fake.chmod(0o755)
            with patch.dict(os.environ, {"NEXUS_HARBOURMASTER": str(fake)}):
                self.assertEqual(APP.find_backend(), fake)

    def test_backend_missing(self):
        with patch.dict(os.environ, {"NEXUS_HARBOURMASTER": "/does/not/exist"}):
            with self.assertRaises(APP.PortError):
                APP.find_backend()


if __name__ == "__main__":
    unittest.main()
