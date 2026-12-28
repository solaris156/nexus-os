#!/usr/bin/env python3
"""Static regression checks for Buildroot package installation and extraction."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def read(path):
    return (ROOT / path).read_text(encoding="utf-8")

def require(path, tokens):
    content = read(path)
    for token in tokens:
        if token not in content:
            raise SystemExit(f"{path}: missing {token!r}")

def main():
    launcher = read("external/package/nexus-launcher/nexus-launcher.mk")
    if "NEXUS_LAUNCHER_INSTALL_TARGET_CMDS" in launcher:
        raise SystemExit("Launcher must not override CMake's default target install")
    require("external/package/nexus-launcher/nexus-launcher.mk", [
        "NEXUS_LAUNCHER_POST_INSTALL_TARGET_HOOKS += NEXUS_LAUNCHER_INSTALL_CONFIG",
        "$(@D)/systems.conf", "$(@D)/sd2-folders.conf",
        "S99nexus-launcher",
    ])
    app = read("external/package/nexus-app-manager/nexus-app-manager.mk")
    if "NEXUS_APP_MANAGER_INSTALL_TARGET_CMDS" in app:
        raise SystemExit("App Manager must use CMake's default target install")
    require("external/package/nexus-app-manager/src/CMakeLists.txt", [
        "add_executable(nexus-app-manager-ui main.cpp)",
        "install(TARGETS nexus-app-manager-ui RUNTIME DESTINATION bin)",
        "install(PROGRAMS nexus-apps nexus-ports DESTINATION bin)",
        "Threads::Threads",
    ])
    require("external/package/nexus-portmaster/nexus-portmaster.mk", [
        "NEXUS_PORTMASTER_SOURCE = PortMaster.zip",
        "define NEXUS_PORTMASTER_EXTRACT_CMDS",
        "$(UNZIP) -d $(@D) $(NEXUS_PORTMASTER_DL_DIR)/$(NEXUS_PORTMASTER_SOURCE)",
        "cp -a $(@D)/PortMaster",
    ])
    print("Buildroot package install/extract checks passed.")

if __name__ == "__main__":
    main()
