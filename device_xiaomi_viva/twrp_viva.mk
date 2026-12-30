#
# SPDX-License-Identifier: Apache-2.0
#

PRODUCT_RELEASE_NAME := viva
DEVICE_PATH := device/xiaomi/viva

$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)
$(call inherit-product, $(DEVICE_PATH)/device.mk)

# Include extracted Android 13 vendor blobs when available.
$(call inherit-product-if-exists, vendor/xiaomi/viva/viva-vendor.mk)
$(call inherit-product, vendor/twrp/config/common.mk)

PRODUCT_NAME := twrp_viva
PRODUCT_DEVICE := viva
PRODUCT_BRAND := Redmi
PRODUCT_MODEL := 2201116TG
PRODUCT_MANUFACTURER := Xiaomi

PRODUCT_GMS_CLIENTID_BASE := android-xiaomi

PRODUCT_BUILD_PROP_OVERRIDES += \
    PRIVATE_BUILD_DESC="viva-user 13 TP1A.220624.014 V816.0.4.0.TGDMIXM release-keys"

BUILD_FINGERPRINT := Redmi/viva_global/viva:13/TP1A.220624.014/V816.0.4.0.TGDMIXM:user/release-keys
