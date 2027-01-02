#!/usr/bin/env python3
"""Static regression checks for Buildroot package installation and extraction."""
from pathlib import Path
import subprocess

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
    require("external/package/nexus-rclone/Config.in", [
        "select BR2_PACKAGE_HOST_UNZIP",
    ])
    require("external/package/nexus-rclone/nexus-rclone.mk", [
        "$(HOST_DIR)/bin/unzip",
    ])
    if "BR2_PACKAGE_NEXUS_RCLONE=y" in read("external/configs/nexus_rg40xx_h_defconfig"):
        raise SystemExit("rclone is optional; if enabled its Config.in must select host-unzip")
    app_ui = read("external/package/nexus-app-manager/src/main.cpp")
    require("external/package/nexus-app-manager/src/main.cpp", [
        "SDLK_t", "SDL_CONTROLLER_BUTTON_LEFTSHOULDER",
        "startTask([](std::string &result)",
        "runPortMasterGui(window, renderer)",
    ])
    launcher = read("external/package/nexus-launcher/src/main.cpp")
    require("external/package/nexus-launcher/src/main.cpp", [
        "releaseDisplay(window, renderer)",
        "restoreDisplay(window, renderer, message)",
        "SDL_QuitSubSystem(SDL_INIT_VIDEO)",
        "SDL_InitSubSystem(SDL_INIT_VIDEO)",
        "SystemEntry settings",
        "Ustawienia RetroArch",
        "toggleRetroArchSetting(selectedSetting, message)",
        "/usr/bin/nexus-retroarch-mode ",
    ])
    require("external/package/nexus-retroarch-mode/Config.in", [
        "depends on BR2_PACKAGE_NEXUS_RETROARCH",
    ])
    require("external/package/nexus-retroarch-mode/nexus-retroarch-mode.mk", [
        "nexus-retroarch-mode",
        "NEXUS_RETROARCH_MODE_SITE_METHOD = local",
    ])
    subprocess.run(
        ["sh", str(ROOT / "scripts/test-nexus-retroarch-mode.sh")],
        check=True,
    )
    subprocess.run(
        ["sh", "-n", str(ROOT / "scripts/import-stockos-retroarch.sh")],
        check=True,
    )
    print("Buildroot package install/extract checks passed.")

if __name__ == "__main__":
    main()
