#!/usr/bin/env python3
"""Offline tests for NEXUS PortMaster adapter."""
import importlib.util, os, tempfile, unittest
from pathlib import Path
from unittest.mock import patch
SCRIPT = Path(__file__).resolve().parents[1] / "external/package/nexus-app-manager/src/nexus-ports"
SPEC = importlib.util.spec_from_file_location("nexus_ports", SCRIPT)
APP = importlib.util.module_from_spec(SPEC); SPEC.loader.exec_module(APP)
class Tests(unittest.TestCase):
    def test_safe_names(self):
        for value in ("../bad", "/tmp/bad", "bad/name", "bad\\\\name"):
            with self.assertRaises(APP.PortError): APP.safe_name(value)
        self.assertEqual(APP.safe_name("2048"), "2048")
    def test_backend_discovery(self):
        with tempfile.TemporaryDirectory() as temp:
            fake = Path(temp) / "harbourmaster"
            fake.write_text("#!/bin/sh\\nexit 0\\n"); fake.chmod(0o755)
            with patch.dict(os.environ, {"NEXUS_HARBOURMASTER": str(fake)}):
                self.assertEqual(APP.find_backend(), fake)
    def test_backend_missing(self):
        with patch.dict(os.environ, {"NEXUS_HARBOURMASTER": "/does/not/exist"}):
            with self.assertRaises(APP.PortError): APP.find_backend()
if __name__ == "__main__": unittest.main()
