#!/usr/bin/env python3
"""Test reversible CPU/GPU governor selection using temporary fake sysfs files."""
import os
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "external/package/nexus-base/nexus-performance"

def run(env, command):
    return subprocess.run(["sh", str(SCRIPT), command], env=env, text=True,
                          stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=False)

def main():
    with tempfile.TemporaryDirectory(prefix="nexus-performance-test-") as tmp:
        root = Path(tmp)
        cpu, gpu = root / "cpu" / "policy0", root / "devfreq" / "1c40000.gpu"
        cpu.mkdir(parents=True); gpu.mkdir(parents=True)
        (cpu / "scaling_governor").write_text("ondemand\n")
        (cpu / "scaling_available_governors").write_text("performance powersave schedutil ondemand\n")
        (gpu / "governor").write_text("powersave\n")
        (gpu / "available_governors").write_text("simple_ondemand performance powersave\n")
        env = os.environ.copy()
        env.update({
            "NEXUS_CPUFREQ_ROOT": str(root / "cpu"),
            "NEXUS_DEVFREQ_ROOT": str(root / "devfreq"),
            "NEXUS_PERF_STATE_DIR": str(root / "run"),
        })
        started = run(env, "game-start")
        if started.returncode:
            raise SystemExit(f"game-start failed: {started.stderr}")
        if (cpu / "scaling_governor").read_text().strip() != "schedutil":
            raise SystemExit("CPU governor was not switched to schedutil")
        if (gpu / "governor").read_text().strip() != "simple_ondemand":
            raise SystemExit("GPU governor was not switched to simple_ondemand")
        run(env, "game-start")
        stopped = run(env, "game-stop")
        if stopped.returncode:
            raise SystemExit(f"game-stop failed: {stopped.stderr}")
        if (cpu / "scaling_governor").read_text().strip() != "ondemand":
            raise SystemExit("CPU governor was not restored")
        if (gpu / "governor").read_text().strip() != "powersave":
            raise SystemExit("GPU governor was not restored")
        if (root / "run" / "original-governors").exists():
            raise SystemExit("performance state file was not removed")
    print("NEXUS performance: temporary CPU/GPU governor selection and restore tests passed.")

if __name__ == "__main__":
    main()
