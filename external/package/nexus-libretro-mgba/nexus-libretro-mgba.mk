################################################################################
# mGBA libretro core
################################################################################

NEXUS_LIBRETRO_MGBA_VERSION = d77f1f6be967d6b13d4a2798f0a24196194bbc29
NEXUS_LIBRETRO_MGBA_SITE = https://github.com/mgba-emu/mgba.git
NEXUS_LIBRETRO_MGBA_SITE_METHOD = git
NEXUS_LIBRETRO_MGBA_LICENSE = MPL-2.0
NEXUS_LIBRETRO_MGBA_LICENSE_FILES = LICENSE
NEXUS_LIBRETRO_MGBA_DEPENDENCIES = zlib libpng

NEXUS_LIBRETRO_MGBA_CONF_OPTS = \
	-DBUILD_LIBRETRO=ON \
	-DBUILD_SDL=OFF \
	-DBUILD_QT=OFF \
	-DBUILD_PERF=OFF \
	-DBUILD_TEST=OFF \
	-DBUILD_SUITE=OFF \
	-DBUILD_CINEMA=OFF \
	-DBUILD_HEADLESS=OFF \
	-DBUILD_EXAMPLE=OFF \
	-DBUILD_PYTHON=OFF \
	-DBUILD_GL=OFF \
	-DBUILD_GLES2=OFF \
	-DBUILD_GLES3=OFF \
	-DSKIP_LIBRARY=ON \
	-DUSE_FFMPEG=OFF \
	-DUSE_EDITLINE=OFF \
	-DUSE_ELF=OFF \
	-DUSE_LZMA=OFF \
	-DUSE_MINIZIP=OFF \
	-DUSE_LIBZIP=OFF \
	-DUSE_SQLITE3=OFF \
	-DUSE_LUA=OFF \
	-DUSE_JSON_C=OFF \
	-DUSE_FREETYPE=OFF \
	-DUSE_DISCORD_RPC=OFF \
	-DUSE_EPOXY=OFF \
	-DUSE_ZLIB=ON \
	-DUSE_PNG=ON \
	-DLIBRETRO_LIBDIR=lib/libretro

# Upstream mGBA's CMake install rule resolves LIBRETRO_LIBDIR to an absolute
# build-tree path in this Buildroot cross-build. Install the produced core
# explicitly into the target's standard libretro directory instead.
define NEXUS_LIBRETRO_MGBA_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/lib/libretro/mgba_libretro.so \
		$(TARGET_DIR)/usr/lib/libretro/mgba_libretro.so
endef

$(eval $(cmake-package))
