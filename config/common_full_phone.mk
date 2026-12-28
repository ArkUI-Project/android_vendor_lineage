# Inherit mobile full common Lineage stuff
$(call inherit-product, vendor/lineage/config/common_mobile_full.mk)

ifneq ($(filter lineage_fuxi lineage_fuxi_gms,$(TARGET_PRODUCT)),)
include vendor/lineage/prebuilt/fuxi-haptics/product.mk
endif

# Enable support of one-handed mode
PRODUCT_PRODUCT_PROPERTIES += \
    ro.support_one_handed_mode?=true

$(call inherit-product, vendor/lineage/config/telephony.mk)
