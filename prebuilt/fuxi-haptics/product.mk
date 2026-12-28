# SPDX-License-Identifier: Apache-2.0
# fuxi QTI FIFO: 24 kHz signed 8-bit. Do not repurpose Android ringtone IDs.
PRODUCT_COPY_FILES += vendor/lineage/prebuilt/fuxi-haptics/primitive_effect_0.bin:$(TARGET_COPY_OUT_VENDOR)/etc/vibrator/primitive_effect_0.bin
PRODUCT_COPY_FILES += vendor/xiaomi/fuxi/proprietary/vendor/etc/vibrator/effect_0.bin:$(TARGET_COPY_OUT_VENDOR)/etc/vibrator/primitive_effect_1.bin
PRODUCT_COPY_FILES += vendor/xiaomi/fuxi/proprietary/vendor/etc/vibrator/effect_3.bin:$(TARGET_COPY_OUT_VENDOR)/etc/vibrator/primitive_effect_2.bin
PRODUCT_COPY_FILES += vendor/xiaomi/fuxi/proprietary/vendor/etc/vibrator/effect_1.bin:$(TARGET_COPY_OUT_VENDOR)/etc/vibrator/primitive_effect_3.bin
PRODUCT_COPY_FILES += vendor/xiaomi/fuxi/proprietary/vendor/etc/vibrator/effect_4.bin:$(TARGET_COPY_OUT_VENDOR)/etc/vibrator/primitive_effect_5.bin

# Prefer a complete optional ODM import. Never mix partial imports with the baseline.
ifeq ($(words $(wildcard vendor/lineage/prebuilt/fuxi-haptics/primitive_effect_[4678].bin)),4)
PRODUCT_COPY_FILES += vendor/lineage/prebuilt/fuxi-haptics/primitive_effect_4.bin:$(TARGET_COPY_OUT_VENDOR)/etc/vibrator/primitive_effect_4.bin
PRODUCT_COPY_FILES += vendor/lineage/prebuilt/fuxi-haptics/primitive_effect_6.bin:$(TARGET_COPY_OUT_VENDOR)/etc/vibrator/primitive_effect_6.bin
PRODUCT_COPY_FILES += vendor/lineage/prebuilt/fuxi-haptics/primitive_effect_7.bin:$(TARGET_COPY_OUT_VENDOR)/etc/vibrator/primitive_effect_7.bin
PRODUCT_COPY_FILES += vendor/lineage/prebuilt/fuxi-haptics/primitive_effect_8.bin:$(TARGET_COPY_OUT_VENDOR)/etc/vibrator/primitive_effect_8.bin
PRODUCT_COPY_FILES += vendor/lineage/prebuilt/fuxi-haptics/primitive_effect_6.bin:$(TARGET_COPY_OUT_VENDOR)/etc/vibrator/effect_21.bin
else
# Stock vendor inputs already pinned by both fuxi build targets.
PRODUCT_COPY_FILES += vendor/xiaomi/fuxi/proprietary/vendor/etc/vibrator/effect_4.bin:$(TARGET_COPY_OUT_VENDOR)/etc/vibrator/primitive_effect_4.bin
PRODUCT_COPY_FILES += vendor/xiaomi/fuxi/proprietary/vendor/etc/vibrator/effect_5.bin:$(TARGET_COPY_OUT_VENDOR)/etc/vibrator/primitive_effect_6.bin
PRODUCT_COPY_FILES += vendor/xiaomi/fuxi/proprietary/vendor/etc/vibrator/effect_2.bin:$(TARGET_COPY_OUT_VENDOR)/etc/vibrator/primitive_effect_7.bin
PRODUCT_COPY_FILES += vendor/xiaomi/fuxi/proprietary/vendor/etc/vibrator/effect_3.bin:$(TARGET_COPY_OUT_VENDOR)/etc/vibrator/primitive_effect_8.bin
PRODUCT_COPY_FILES += vendor/xiaomi/fuxi/proprietary/vendor/etc/vibrator/effect_2.bin:$(TARGET_COPY_OUT_VENDOR)/etc/vibrator/effect_21.bin
endif
