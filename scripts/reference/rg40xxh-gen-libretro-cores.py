#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Generator pakietów Buildroot dla rdzeni libretro (RetroArch).

Źródło prawdy: package/libretro-cores/cores.tsv
Wynik:         package/libretro-<nazwa>/{Config.in,libretro-<nazwa>.mk,libretro-<nazwa>.hash}
               package/libretro-cores/Config.in (menu ze wszystkimi rdzeniami)

Użycie:
  scripts/gen-libretro-cores.py            # generuje pliki z przypiętych commitów
  scripts/gen-libretro-cores.py --update   # pobiera najnowsze commity (HEAD),
                                           # liczy sumy sha256 i generuje pliki

Zmienna LIBRETRO_DL_DIR=<katalog> pozwala liczyć sumy z lokalnie pobranych
archiwów zamiast pobierać je ponownie z GitHub.

Typy:
  make       - archiwum GitHub + Makefile libretro
  cmake      - archiwum GitHub + CMake (-DBUILD_LIBRETRO=ON / -DLIBRETRO=ON)
  git-make   - klon git z submodułami + Makefile (sumy liczy Buildroot)
  git-cmake  - klon git z submodułami + CMake
"""
import hashlib
import os
import subprocess
import sys
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PKG = os.path.join(ROOT, "package")
TSV = os.path.join(PKG, "libretro-cores", "cores.tsv")


def read_table():
    rows = []
    with open(TSV, encoding="utf-8") as f:
        for line in f:
            if not line.strip() or line.startswith("#"):
                continue
            c = line.rstrip("\n").split("\t")
            rows.append(dict(name=c[0], repo=c[1], ver=c[2], so=c[3], dir=c[4],
                             makefile=c[5], opts=c[6], type=c[7], system=c[8],
                             default=c[9]))
    return rows


def write_table(rows):
    with open(TSV, encoding="utf-8") as f:
        header = f.readline()
    with open(TSV, "w", encoding="utf-8") as f:
        f.write(header)
        for r in rows:
            f.write("\t".join([r["name"], r["repo"], r["ver"], r["so"], r["dir"],
                               r["makefile"], r["opts"], r["type"], r["system"],
                               r["default"]]) + "\n")


def pkg_name(r):
    return "libretro-" + r["name"]


def var(r):
    return pkg_name(r).upper().replace("-", "_")


def kconf(r):
    return "BR2_PACKAGE_" + var(r)


def tarball_url(r):
    repo = r["repo"].split("/")[1]
    return "https://github.com/%s/archive/%s/%s-%s.tar.gz" % (r["repo"], r["ver"], repo, r["ver"])


def sha256_url(url):
    h = hashlib.sha256()
    with urllib.request.urlopen(url, timeout=300) as resp:
        while True:
            chunk = resp.read(1 << 20)
            if not chunk:
                break
            h.update(chunk)
    return h.hexdigest()


def sha256_local(r):
    """Suma z lokalnie pobranego archiwum (katalog w zmiennej LIBRETRO_DL_DIR,
    pliki <nazwa>-<commit>.tar.gz lub libretro-<nazwa>-<commit>.tar.gz)."""
    d = os.environ.get("LIBRETRO_DL_DIR")
    if not d:
        return None
    for fn in ("%s-%s.tar.gz" % (r["name"], r["ver"]),
               "%s-%s.tar.gz" % (pkg_name(r), r["ver"])):
        p = os.path.join(d, fn)
        if os.path.exists(p):
            h = hashlib.sha256()
            with open(p, "rb") as f:
                for chunk in iter(lambda: f.read(1 << 20), b""):
                    h.update(chunk)
            return h.hexdigest()
    return None


def latest_sha(repo):
    out = subprocess.check_output(["git", "ls-remote", "https://github.com/%s" % repo, "HEAD"],
                                  text=True)
    return out.split()[0]


def gen_config_in(r):
    gl = r["name"] in ("mupen64plus-next", "flycast", "ppsspp")
    s = 'config %s\n\tbool "%s (%s)"\n' % (kconf(r), r["so"], r["system"])
    s += "\tdepends on BR2_PACKAGE_RETROARCH\n"
    s += "\tdepends on BR2_INSTALL_LIBSTDCPP\n"
    if gl:
        s += "\tdepends on BR2_PACKAGE_HAS_LIBGLES\n"
    if r["type"].endswith("cmake"):
        s += "\tdepends on BR2_TOOLCHAIN_GCC_AT_LEAST_9\n"
    if r["default"] == "y":
        s += "\tdefault y if BR2_PACKAGE_LIBRETRO_CORES_DEFAULT\n"
    s += "\thelp\n\t  Rdzeń libretro: %s.\n\n\t  https://github.com/%s\n" % (r["system"], r["repo"])
    return s


def gen_mk(r):
    V = var(r)
    so = r["so"] + "_libretro.so"
    d = r["dir"]
    out = []
    out.append("#" * 80)
    out.append("#")
    out.append("# %s - %s" % (pkg_name(r), r["system"]))
    out.append("# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,")
    out.append("# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.")
    out.append("#")
    out.append("#" * 80)
    out.append("")
    out.append("%s_VERSION = %s" % (V, r["ver"]))
    if r["type"].startswith("git"):
        out.append("%s_SITE = https://github.com/%s.git" % (V, r["repo"]))
        out.append("%s_SITE_METHOD = git" % V)
        out.append("%s_GIT_SUBMODULES = YES" % V)
    else:
        owner, repo = r["repo"].split("/")
        out.append("%s_SITE = $(call github,%s,%s,$(%s_VERSION))" % (V, owner, repo, V))
    out.append("%s_LICENSE = rozne (patrz repozytorium rdzenia)" % V)
    out.append("%s_DEPENDENCIES = retroarch" % V)
    out.append("")

    if not r["type"].endswith("cmake"):
        out.append("define %s_BUILD_CMDS" % V)
        out.append("\t$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/%s -f %s \\" % (d, r["makefile"]))
        out.append("\t\t$(LIBRETRO_CORE_MAKE_OPTS) %s" % r["opts"])
        out.append("endef")
        out.append("")
        out.append("define %s_INSTALL_TARGET_CMDS" % V)
        out.append("\t$(call LIBRETRO_CORE_INSTALL,$(@D),%s)" % so)
        out.append("endef")
        out.append("")
        out.append("$(eval $(generic-package))")
    else:
        # CMake
        out.append("%s_SUPPORTS_IN_SOURCE_BUILD = NO" % V)
        if r["name"] == "mgba":
            out.append("%s_CONF_OPTS = -DBUILD_LIBRETRO=ON -DBUILD_SDL=OFF -DBUILD_QT=OFF \\" % V)
            out.append("\t-DBUILD_SHARED=OFF -DBUILD_STATIC=OFF -DSKIP_LIBRARY=ON \\")
            out.append("\t-DBUILD_GL=OFF -DBUILD_GLES2=OFF -DBUILD_GLES3=OFF -DUSE_DISCORD_RPC=OFF \\")
            out.append("\t-DUSE_FFMPEG=OFF -DUSE_MINIZIP=OFF -DUSE_LIBZIP=OFF -DUSE_SQLITE3=OFF \\")
            out.append("\t-DUSE_EDITLINE=OFF -DUSE_ELF=OFF -DUSE_LUA=OFF -DUSE_JSON_C=OFF")
        elif r["name"] == "flycast":
            out.append("%s_DEPENDENCIES += libgles" % V)
            out.append("%s_CONF_OPTS = -DLIBRETRO=ON -DUSE_GLES=ON -DUSE_VULKAN=OFF \\" % V)
            out.append("\t-DUSE_OPENMP=OFF -DWITH_SYSTEM_ZLIB=ON -DUSE_HOST_LIBZIP=OFF")
            out.append("%s_DEPENDENCIES += zlib" % V)
        elif r["name"] == "ppsspp":
            out.append("%s_DEPENDENCIES += libgles libegl" % V)
            out.append("%s_CONF_OPTS = -DLIBRETRO=ON -DUSING_GLES2=ON -DUSING_EGL=OFF \\" % V)
            out.append("\t-DUSING_X11_VULKAN=OFF -DVULKAN=OFF -DUSE_DISCORD=OFF -DUSE_MINIUPNPC=OFF \\")
            out.append("\t-DUSE_SYSTEM_FFMPEG=OFF -DUSE_FFMPEG=ON -DHEADLESS=OFF -DUNITTEST=OFF \\")
            out.append("\t-DUSE_WAYLAND_WSI=OFF -DUSING_FBDEV=OFF -DARM64=ON")
        out.append("%s_CONF_ENV = $(LIBRETRO_CORE_MAKE_ENV)" % V)
        out.append("")
        out.append("define %s_INSTALL_TARGET_CMDS" % V)
        out.append("\t$(call LIBRETRO_CORE_INSTALL,$(@D),%s)" % so)
        out.append("endef")
        out.append("")
        out.append("$(eval $(cmake-package))")
    return "\n".join(out) + "\n"


def gen_hash(r, digest):
    fname = "%s-%s.tar.gz" % (pkg_name(r), r["ver"])
    return "# Suma liczona lokalnie z archiwum GitHub (scripts/gen-libretro-cores.py)\nsha256  %s  %s\n" % (digest, fname)


def existing_hash(r):
    p = os.path.join(PKG, pkg_name(r), pkg_name(r) + ".hash")
    want = "%s-%s.tar.gz" % (pkg_name(r), r["ver"])
    if os.path.exists(p):
        for line in open(p):
            parts = line.split()
            if len(parts) == 3 and parts[0] == "sha256" and parts[2] == want:
                return parts[1]
    return None


def main():
    update = "--update" in sys.argv
    rows = read_table()
    if update:
        for r in rows:
            if r["ver"].startswith("v"):
                continue  # przypięty tag wydania - aktualizuj ręcznie
            r["ver"] = latest_sha(r["repo"])
            print("  %-20s %s" % (r["name"], r["ver"]))
        write_table(rows)

    menu = ['# PLIK GENEROWANY przez scripts/gen-libretro-cores.py',
            'menuconfig BR2_PACKAGE_LIBRETRO_CORES',
            '\tbool "Rdzenie libretro (emulatory dla RetroArch)"',
            '\tdepends on BR2_PACKAGE_RETROARCH',
            '\thelp', '\t  Zestaw rdzeni libretro dla RetroArch.', '',
            'if BR2_PACKAGE_LIBRETRO_CORES', '',
            'config BR2_PACKAGE_LIBRETRO_CORES_DEFAULT',
            '\tbool "Zaznacz domyślny (zalecany dla H700) zestaw rdzeni"',
            '\tdefault y', '']
    for r in rows:
        pdir = os.path.join(PKG, pkg_name(r))
        os.makedirs(pdir, exist_ok=True)
        with open(os.path.join(pdir, "Config.in"), "w") as f:
            f.write(gen_config_in(r))
        with open(os.path.join(pdir, pkg_name(r) + ".mk"), "w") as f:
            f.write(gen_mk(r))
        # Rdzenie typu git* (z submodułami): plik .hash nie jest nadpisywany.
        # Sumę liczy się z archiwum utworzonego przez "make libretro-<n>-source"
        # (output/../dl/libretro-<n>/*-git4.tar.gz) i wpisuje ręcznie.
        if not r["type"].startswith("git"):
            digest = existing_hash(r)
            if digest is None:
                digest = sha256_local(r)
            if digest is None:
                print("  liczę sha256: %s" % r["name"])
                digest = sha256_url(tarball_url(r))
            with open(os.path.join(pdir, pkg_name(r) + ".hash"), "w") as f:
                f.write(gen_hash(r, digest))
        menu.append('source "$BR2_EXTERNAL_RG40XXH_PATH/package/%s/Config.in"' % pkg_name(r))
    menu += ['', 'endif', '']
    with open(os.path.join(PKG, "libretro-cores", "Config.in"), "w") as f:
        f.write("\n".join(menu))
    print("Wygenerowano %d pakietów rdzeni." % len(rows))


if __name__ == "__main__":
    main()
