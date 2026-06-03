ARCHS = arm64
TARGET = iphone:clang:16.5:13.0
INSTALL_TARGET_PROCESSES = battlecats battlecatsen

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = DaikoSync

DaikoSync_FILES = Tweak.xm \
    Sources/DAMenuViewController.m \
    Sources/DACategoryViewController.m \
    Sources/DAExecutionViewController.m \
    Sources/DANetworkManager.m \
    Sources/DACodeInputViewController.m \
    Sources/DAResultViewController.m

DaikoSync_CFLAGS = -fobjc-arc -Wno-unused-variable
DaikoSync_FRAMEWORKS = UIKit Foundation

include $(THEOS_MAKE_PATH)/tweak.mk
