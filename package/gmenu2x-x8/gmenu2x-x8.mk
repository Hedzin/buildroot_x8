################################################################################
#
# gmenu2x-x8
#
################################################################################

GMENU2X_X8_VERSION = 8954849
GMENU2X_X8_SITE = $(TOPDIR)/../GMenu2X_X8
GMENU2X_X8_SITE_METHOD = local
GMENU2X_X8_LICENSE = GPL-2.0+
GMENU2X_X8_LICENSE_FILES = COPYING
GMENU2X_X8_DEPENDENCIES = sdl sdl_ttf libpng freetype
GMENU2X_X8_AUTORECONF = YES
GMENU2X_X8_CONF_ENV = SDL_CONFIG=$(STAGING_DIR)/usr/bin/sdl-config
GMENU2X_X8_CONF_OPTS = \
	--enable-platform=x8 \
	--disable-inotify \
	--disable-cpufreq

define GMENU2X_X8_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) \
		CC="$(TARGET_CC)" CXX="$(TARGET_CXX)" \
		CFLAGS="$(TARGET_CFLAGS) $(GMENU2X_X8_CFLAGS)" \
		CXXFLAGS="$(TARGET_CXXFLAGS)" LDFLAGS="$(TARGET_LDFLAGS)"
endef

define GMENU2X_X8_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/src/gmenu2x $(TARGET_DIR)/mnt/gmenu2x/gmenu2x
	mkdir -p $(TARGET_DIR)/usr/share/gmenu2x/skins
	cp -r $(@D)/data/translations $(@D)/data/about.txt $(TARGET_DIR)/usr/share/gmenu2x/
	cp -r $(@D)/data/skins/800x480/. $(TARGET_DIR)/usr/share/gmenu2x/skins/
	cp -r $(@D)/data/platform/x8/. $(TARGET_DIR)/usr/share/gmenu2x/
endef

$(eval $(autotools-package))
