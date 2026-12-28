#!/usr/bin/env python3
"""Offline tests for the NEXUS wrapper around the upstream PortMaster CLI."""
import importlib.util
import json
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

    def test_nexus_environment(self):
        with patch.dict("os.environ", {}, clear=True):
            env = APP.environment()
        self.assertEqual(env["XDG_DATA_HOME"], "/userdata/system")
        self.assertEqual(env["HM_TOOLS_DIR"], "/userdata/system")
        self.assertEqual(env["HM_PORTS_DIR"], "/userdata/roms/ports")
        self.assertEqual(env["SDL_VIDEODRIVER"], "kmsdrm")
        self.assertEqual(env["SDL_AUDIODRIVER"], "alsa")

    def test_harbourmaster_json_catalog_is_formatted_for_gui(self):
        raw = json.dumps({
            "ports": [{
                "name": "2048",
                "attr": {
                    "title": "2048",
                    "desc": "Puzzle game",
                    "runtime": "frt_3.2.3",
                    "arch": "aarch64",
                },
            }]
        })
        lines = APP.format_port_list(raw).splitlines()
        self.assertEqual(len(lines), 1)
        self.assertEqual(lines[0].split("\\t"), [
            "2048", "2048", "Puzzle game", "aarch64", "frt_3.2.3"
        ])

    def test_harbourmaster_json_catalog_rejects_bad_data(self):
        with self.assertRaises(APP.PortError):
            APP.format_port_list("not-json")
        with self.assertRaises(APP.PortError):
            APP.format_port_list('{"ports": {}}')

    def test_backend_timeout_is_reported(self):
        with tempfile.TemporaryDirectory() as temp:
            fake = Path(temp) / "harbourmaster"
            fake.write_text("#!/bin/sh\\nexit 0\\n", encoding="utf-8")
            fake.chmod(0o755)
            timeout = __import__("subprocess").TimeoutExpired([str(fake)], APP.COMMAND_TIMEOUT)
            with patch.object(APP, "BACKEND", fake), patch.object(APP.subprocess, "run", side_effect=timeout) as run:
                with self.assertRaises(APP.PortError) as error:
                    APP.run_tool(fake, "update")
            self.assertIn("nie odpowiedział", str(error.exception))
            self.assertEqual(run.call_args.kwargs["timeout"], APP.COMMAND_TIMEOUT)

    def test_backend_command_delegation(self):
        with tempfile.TemporaryDirectory() as temp:
            fake = Path(temp) / "harbourmaster"
            fake.write_text("#!/bin/sh\nexit 0\n", encoding="utf-8")
            fake.chmod(0o755)
            completed = __import__("subprocess").CompletedProcess([str(fake), "runtimes_list"], 0, "runtime-aarch64", "")
            with patch.object(APP, "BACKEND", fake), patch.object(APP.subprocess, "run", return_value=completed) as run:
                output = APP.run_tool(fake, "runtimes_list")
            self.assertEqual(output, "runtime-aarch64")
            self.assertEqual(run.call_args.args[0], [str(fake), "runtimes_list"])
            self.assertEqual(run.call_args.kwargs["cwd"], str(APP.PM_DIR))


if __name__ == "__main__":
    unittest.main()
