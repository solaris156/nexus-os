#!/usr/bin/env python3
"""Test opt-in Syncthing scan-on-game-exit without a running Syncthing instance."""
import os
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "external/package/nexus-syncthing/nexus-syncthing"
CONFIG = ROOT / "external/package/nexus-syncthing/Config.in"

def main():
    if "select BR2_PACKAGE_WGET" not in CONFIG.read_text():
        raise SystemExit("Syncthing package must select wget for local REST API scans")
    with tempfile.TemporaryDirectory(prefix="nexus-sync-test-") as tmp:
        root = Path(tmp)
        home, bin_dir = root / "home", root / "bin"
        home.mkdir(); bin_dir.mkdir()
        (home / "config.xml").write_text("<configuration>\n  <gui>\n    <apikey>test-api-key-123</apikey>\n  </gui>\n</configuration>\n")
        pidof = bin_dir / "pidof"
        pidof.write_text("#!/bin/sh\n[ \"$NEXUS_TEST_RUNNING\" = 1 ]\n")
        wget = bin_dir / "wget"
        wget.write_text("#!/bin/sh\nprintf '%s\\n' \"$*\" >\"$NEXUS_TEST_WGET_LOG\"\n")
        pidof.chmod(0o755); wget.chmod(0o755)
        env = os.environ.copy()
        env.update({
            "NEXUS_SYNCTHING_HOME": str(home),
            "NEXUS_SYNCTHING_PIDOF": str(pidof),
            "NEXUS_SYNCTHING_WGET": str(wget),
            "NEXUS_TEST_RUNNING": "1",
            "NEXUS_TEST_WGET_LOG": str(root / "wget.log"),
        })
        subprocess.run(["sh", str(SCRIPT), "scan"], env=env, check=True)
        if (root / "wget.log").exists():
            raise SystemExit("Syncthing scan ran without explicit opt-in")
        subprocess.run(["sh", str(SCRIPT), "scan-on-exit", "on"], env=env, check=True)
        env["NEXUS_TEST_RUNNING"] = "0"
        subprocess.run(["sh", str(SCRIPT), "scan"], env=env, check=True)
        if (root / "wget.log").exists():
            raise SystemExit("Syncthing scan ran while daemon was stopped")
        env["NEXUS_TEST_RUNNING"] = "1"
        subprocess.run(["sh", str(SCRIPT), "scan"], env=env, check=True)
        request = (root / "wget.log").read_text()
        if "X-API-Key: test-api-key-123" not in request or "/rest/db/scan" not in request:
            raise SystemExit("Syncthing scan did not call the authenticated REST endpoint")
        subprocess.run(["sh", str(SCRIPT), "scan-on-exit", "off"], env=env, check=True)
        (root / "wget.log").unlink()
        subprocess.run(["sh", str(SCRIPT), "scan"], env=env, check=True)
        if (root / "wget.log").exists():
            raise SystemExit("Syncthing scan ran after opt-out")
    print("NEXUS Syncthing: opt-in scan-on-game-exit tests passed.")

if __name__ == "__main__":
    main()
