# Copyright (C) 2026 The ArkUI Project
# SPDX-License-Identifier: Apache-2.0

# Integrate TrebleDroid components into the existing system-only product.
# Its standalone base.mk also replaces the GSI base, adbd, OTA and sepolicy.
_arkui_phh_files := \
    device/phh/treble/interfaces.xml \
    device/phh/treble/privapp-permissions-me.phh.treble.app.xml \
    device/phh/treble/sysconfig-me.phh.treble.app.xml \
    device/phh/treble/app/InCallService/Android.bp \
    vendor/hardware_overlay/overlay.mk \
    vendor/hardware_overlay/TrebleApp/app.apk \
    vendor/interfaces/Android.bp \
    packages/apps/QcRilAm/Android.bp
_arkui_phh_missing := $(filter-out $(wildcard $(_arkui_phh_files)),$(_arkui_phh_files))
ifneq ($(_arkui_phh_missing),)
$(error Missing PHH files: $(_arkui_phh_missing). Run arkui-builder --prepare-dependencies --select 1,2)
endif
_arkui_phh_files :=
_arkui_phh_missing :=

# Blueprint applies the most specific prefix. Only import the in-call app
# and the HIDL interfaces referenced by TrebleApp's shared-library XML.
PRODUCT_SOURCE_ROOT_DIRS += \
    -device/phh/treble/ \
    device/phh/treble/app/InCallService/ \
    -vendor/interfaces/ \
    vendor/interfaces/Android.bp \
    vendor/interfaces/vendor/huawei/hardware/biometrics/fingerprint/2.1/ \
    vendor/interfaces/vendor/huawei/hardware/tp/1.0/ \
    vendor/interfaces/vendor/xiaomi/hardware/displayfeature/1.0/

# The pinned upstream list still names two apps now built into TrebleApp.
include vendor/hardware_overlay/overlay.mk
PRODUCT_PACKAGES := $(filter-out HardwareOverlayPicker QtiAudio,$(PRODUCT_PACKAGES))
PRODUCT_PACKAGES += \
    NoCutoutOverlay \
    MtkInCallService \
    QcRilAm \
    android.hidl.manager-V1.0-java \
    vendor.huawei.hardware.biometrics.fingerprint-V2.1-java \
    vendor.huawei.hardware.tp-V1.0-java \
    vendor.qti.hardware.radio.am-V1.0-java \
    vendor.qti.qcril.am-V1.0-java \
    vendor.xiaomi.hardware.displayfeature-V1.0-java

PRODUCT_COPY_FILES += \
    device/phh/treble/interfaces.xml:system/etc/permissions/interfaces.xml \
    device/phh/treble/privapp-permissions-me.phh.treble.app.xml:system/etc/permissions/privapp-permissions-me.phh.treble.app.xml \
    device/phh/treble/sysconfig-me.phh.treble.app.xml:system/etc/sysconfig/sysconfig-me.phh.treble.app.xml \
    vendor/lineage/config/arkui-phh.rc:system/etc/init/arkui-phh.rc

PRODUCT_PRODUCT_PROPERTIES += ro.arkui.gsi.phh=true
