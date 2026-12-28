#
# Copyright (C) 2026 The ArkUI Project
# SPDX-License-Identifier: Apache-2.0
#

ifeq ($(wildcard vendor/gapps/arm64/arm64-vendor.mk),)
$(error ArkUI GMS requires vendor/gapps; run arkui-builder with --prepare-dependencies)
endif

# Use the explicit MindTheGapps integration instead of partner_gms.
WITH_GMS := false

$(call inherit-product, device/xiaomi/fuxi/lineage_fuxi.mk)
$(call inherit-product, vendor/gapps/arm64/arm64-vendor.mk)

PRODUCT_NAME := lineage_fuxi_gms
PRODUCT_GMS_CLIENTID_BASE := android-xiaomi
