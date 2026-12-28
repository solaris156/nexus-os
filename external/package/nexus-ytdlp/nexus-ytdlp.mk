################################################################################
# NEXUS yt-dlp - pinned standalone ARM64 release binary
################################################################################
NEXUS_YTDLP_VERSION = 2026.12.12
NEXUS_YTDLP_SOURCE = yt-dlp_linux_aarch64
NEXUS_YTDLP_SITE = https://github.com/yt-dlp/yt-dlp/releases/download/$(NEXUS_YTDLP_VERSION)
NEXUS_YTDLP_LICENSE = Unlicense
NEXUS_YTDLP_INSTALL_TARGET = YES

define NEXUS_YTDLP_EXTRACT_CMDS
	mkdir -p $(@D)
	cp $(NEXUS_YTDLP_DL_DIR)/$(NEXUS_YTDLP_SOURCE) $(@D)/yt-dlp
endef

define NEXUS_YTDLP_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/yt-dlp $(TARGET_DIR)/usr/bin/yt-dlp
endef

$(eval $(generic-package))
