#!/usr/bin/env python3
"""Static regression tests for NEXUS launcher backend declarations."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CONFIG = ROOT / "external/package/nexus-launcher/src/systems.conf"
SOURCE = ROOT / "external/package/nexus-launcher/src/main.cpp"


def main() -> None:
    systems = {}
    for raw in CONFIG.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        fields = [part.strip() for part in line.split("|")]
        if len(fields) not in (4, 5):
            raise AssertionError(f"Invalid systems.conf row ({len(fields)} fields): {line}")
        system_id, name, target, extensions = fields[:4]
        backend = fields[4] if len(fields) == 5 else "libretro"
        if backend not in {"libretro", "standalone"}:
            raise AssertionError(f"Unsupported backend {backend!r} for {system_id}")
        if not system_id or not name or not extensions:
            raise AssertionError(f"Incomplete system declaration: {line}")
        if system_id != "ports":
            if backend == "standalone" and not target.startswith("/usr/bin/"):
                raise AssertionError(f"Standalone executable must use an absolute /usr/bin path: {line}")
            if backend == "libretro" and not target.startswith("/usr/lib/libretro/"):
                raise AssertionError(f"Libretro core must use /usr/lib/libretro: {line}")
        if system_id in systems:
            raise AssertionError(f"Duplicate system id: {system_id}")
        systems[system_id] = (backend, target)

    expected = {
        "gb": ("libretro", "/usr/lib/libretro/gambatte_libretro.so"),
        "gba": ("libretro", "/usr/lib/libretro/mgba_libretro.so"),
        "nes": ("libretro", "/usr/lib/libretro/fceumm_libretro.so"),
        "psp": ("standalone", "/usr/bin/PPSSPPSDL"),
    }
    for system_id, declaration in expected.items():
        if systems.get(system_id) != declaration:
            raise AssertionError(f"{system_id}: expected {declaration}, got {systems.get(system_id)}")

    source = SOURCE.read_text(encoding="utf-8")
    required = (
        'std::string backend = "libretro";',
        'item.backend = lower(fields[4]);',
        'const bool standalone = system.backend == "standalone";',
        'execl(executable.c_str(), argv0.c_str(), rom.c_str(), static_cast<char *>(nullptr));',
        'execl(executable.c_str(), "retroarch", "--config",',
    )
    for fragment in required:
        if fragment not in source:
            raise AssertionError(f"Launcher backend implementation missing: {fragment}")

    print(f"PASS: {len(systems)} system declarations; standalone and libretro paths verified")


if __name__ == "__main__":
    main()
