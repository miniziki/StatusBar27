export THEOS_PACKAGE_SCHEME = rootless
export ARCHS = arm64e
export TARGET = iphone:clang:16.5:16.0
INSTALL_TARGET_PROCESSES = SpringBoard

# Theos' Linux clang 11 emits the pre-iOS 14 arm64e ABI, which iOS 18 will not
# load. The distribution's clang (20 or newer) emits the current one.
ifeq ($(shell uname -s),Linux)
SB27_LD := $(THEOS)/toolchain/linux/iphone/bin/ld
export TARGET_CC := clang
export TARGET_CXX := clang++
export TARGET_LD := clang --ld-path=$(SB27_LD) -mlinker-version=609
endif

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = StatusBar27

StatusBar27_FILES = Tweak.x SB27Renderer.m SB27Settings.m
StatusBar27_CFLAGS = -fobjc-arc -Wall -Wextra -Wno-unused-parameter -Werror
StatusBar27_FRAMEWORKS = UIKit QuartzCore CoreGraphics CoreText

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += prefs
include $(THEOS_MAKE_PATH)/aggregate.mk
