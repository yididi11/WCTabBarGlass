TARGET := iphone:clang:latest:15.0
THEOS_PACKAGE_SCHEME ?= rootless
ARCHS = arm64 arm64e
ifeq ($(THEOS_PACKAGE_SCHEME),)
TARGET := iphone:clang:latest:14.0
endif
INSTALL_TARGET_PROCESSES = WeChat
include $(THEOS)/makefiles/common.mk
TWEAK_NAME = WCTabBarGlass
WCTabBarGlass_FILES = Tweak.x Artwork.S WCGAboutSection.m WCGSupportPanel.m
WCTabBarGlass_CFLAGS = -fobjc-arc -Wno-deprecated-declarations -Werror=unguarded-availability-new
WCTabBarGlass_FRAMEWORKS = UIKit QuartzCore
WCTabBarGlass_LOGOS_DEFAULT_GENERATOR = internal
ifeq ($(THEOS_PACKAGE_SCHEME),roothide)
WCTabBarGlass_LDFLAGS += -Wl,-rpath,@loader_path/.jbroot/Library/Frameworks -Wl,-rpath,@loader_path/.jbroot/usr/lib
endif
before-package::
	@if [ -z "$(THEOS_PACKAGE_SCHEME)" ]; then sed -i '' -e 's/^Architecture:.*/Architecture: iphoneos-arm/' -e 's/firmware (>= 15.0)/firmware (>= 14.0)/' $(THEOS_STAGING_DIR)/DEBIAN/control; fi
	@if [ "$(THEOS_PACKAGE_SCHEME)" = roothide ]; then sed -i '' 's/^Package:.*/Package: im.mjh.wctabbarglass.roothide/; s/com.mjh.wctabbarglass$$/com.mjh.wctabbarglass.roothide/; s/^Architecture:.*/Architecture: iphoneos-arm64e/; s/^Name:.*/Name: 微信底栏玻璃 (Roothide)/' $(THEOS_STAGING_DIR)/DEBIAN/control; fi
include $(THEOS_MAKE_PATH)/tweak.mk
