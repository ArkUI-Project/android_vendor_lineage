# Inherit common mobile Lineage stuff
$(call inherit-product, vendor/lineage/config/common.mk)

# ArkUI native small windows, built from frameworks/base.
PRODUCT_ENFORCE_RRO_EXCLUDED_OVERLAYS += vendor/lineage/overlay/arkui-mobile
PRODUCT_PACKAGE_OVERLAYS += vendor/lineage/overlay/arkui-mobile

# ArkUI default wallpaper.
PRODUCT_COPY_FILES += \
    vendor/lineage/prebuilt/common/media/wallpaper/arkui-clear-blue.png:$(TARGET_COPY_OUT_PRODUCT)/media/wallpaper/arkui-clear-blue.png

PRODUCT_PRODUCT_PROPERTIES += \
    ro.config.wallpaper=/product/media/wallpaper/arkui-clear-blue.png

# Include AOSP audio files
$(call inherit-product-if-exists, frameworks/base/data/sounds/AudioPackage14.mk)
include vendor/lineage/config/aosp_audio.mk

# Include Lineage audio files
include vendor/lineage/config/lineage_audio.mk

# Default notification/alarm sounds
PRODUCT_PRODUCT_PROPERTIES += \
    ro.config.notification_sound=Argon.ogg \
    ro.config.alarm_alert=Hassium.ogg

# Apps
PRODUCT_PACKAGES += \
    ArkuiFrameworkOverlay \
    ArkSidebar \
    ArkGame \
    ArkWheel \
    ArkRecognition \
    ArkAssistant \
    AvatarPicker \
    Backgrounds \
    Gallery2 \
    Albums \
    LatinIME

# All ARM64 products shipped by ArkUI use CyIME as their factory keyboard.
# The upstream APK only includes ARM64 native libraries.
ifneq ($(filter lineage_gsi_arkui_arm64 lineage_gsi_arkui_gms_arm64 lineage_raphael lineage_sagit lineage_mondrian,$(TARGET_PRODUCT)),)
PRODUCT_PACKAGES += ArkuiCyIME
PRODUCT_PACKAGE_OVERLAYS += vendor/lineage/overlay/arkui-cyime
PRODUCT_ENFORCE_RRO_EXCLUDED_OVERLAYS += vendor/lineage/overlay/arkui-cyime
endif

# K60 ships the full-size bilingual offline speech models.
ifeq ($(TARGET_PRODUCT),lineage_mondrian)
PRODUCT_PACKAGES += ArkVoice
ifneq ($(wildcard packages/apps/Markleaf/Markleaf.apk),)
PRODUCT_PACKAGES += Markleaf
endif
endif

# An authorized product can explicitly opt in to the proprietary Via prebuilt.
ifeq ($(WITH_ARKUI_VIA),true)
PRODUCT_PACKAGES += ViaBrowser
PRODUCT_ENFORCE_RRO_EXCLUDED_OVERLAYS += vendor/lineage/overlay/arkui-via
PRODUCT_PACKAGE_OVERLAYS += vendor/lineage/overlay/arkui-via
endif

ifeq ($(PRODUCT_TYPE), go)
PRODUCT_PACKAGES += \
    Launcher3QuickStepGo

PRODUCT_DEXPREOPT_SPEED_APPS += \
    Launcher3QuickStepGo
else
PRODUCT_PACKAGES += \
    Launcher3QuickStep

PRODUCT_DEXPREOPT_SPEED_APPS += \
    Launcher3QuickStep
endif

PRODUCT_PACKAGES += \
    Launcher3Overlay

# Charger
PRODUCT_PACKAGES += \
    charger_res_images

ifneq ($(WITH_LINEAGE_CHARGER),false)
PRODUCT_PACKAGES += \
    lineage_charger_animation \
    lineage_charger_animation_vendor
endif

# Credential storage
PRODUCT_PACKAGES += \
    android.software.credentials.prebuilt.xml

# Legal
PRODUCT_PRODUCT_PROPERTIES += \
    ro.lineagelegal.url=https://lineageos.org/legal

# Media
PRODUCT_PRODUCT_PROPERTIES += \
    media.recorder.show_manufacturer_and_model=true

# SystemUI plugins
PRODUCT_PACKAGES += \
    QuickAccessWallet

# TextClassifier
PRODUCT_PACKAGES += \
    libtextclassifier_annotator_en_model \
    libtextclassifier_annotator_universal_model \
    libtextclassifier_actions_suggestions_universal_model \
    libtextclassifier_lang_id_model

PRODUCT_ARTIFACT_PATH_REQUIREMENT_ALLOWED_LIST += \
    system/etc/textclassifier/actions_suggestions.universal.model \
    system/etc/textclassifier/lang_id.model \
    system/etc/textclassifier/textclassifier.en.model \
    system/etc/textclassifier/textclassifier.universal.model

# Themes
PRODUCT_PACKAGES += \
    LineageBlackTheme \
    ThemePicker \
    ThemesStub
