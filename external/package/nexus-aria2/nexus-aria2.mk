################################################################################
# NEXUS aria2 - source-built command-line downloader
################################################################################
NEXUS_ARIA2_VERSION = 1.37.0
NEXUS_ARIA2_SITE = https://github.com/aria2/aria2/releases/download/release-$(NEXUS_ARIA2_VERSION)
NEXUS_ARIA2_SOURCE = aria2-$(NEXUS_ARIA2_VERSION).tar.xz
NEXUS_ARIA2_LICENSE = GPL-2.0+
NEXUS_ARIA2_LICENSE_FILES = COPYING
NEXUS_ARIA2_INSTALL_STAGING = NO
NEXUS_ARIA2_INSTALL_TARGET = YES
NEXUS_ARIA2_DEPENDENCIES = host-pkgconf openssl zlib

NEXUS_ARIA2_CONF_OPTS = \
	--disable-nls \
	--disable-xmltest \
	--disable-bittorrent \
	--disable-metalink \
	--disable-websocket \
	--with-openssl \
	--without-gnutls \
	--without-libgcrypt \
	--without-libxml2 \
	--without-libexpat \
	--without-sqlite3 \
	--without-libssh2 \
	--without-libuv

$(eval $(autotools-package))
