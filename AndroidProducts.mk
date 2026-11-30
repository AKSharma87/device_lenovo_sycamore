# Inherit from AOSP 64-bit base configuration
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)

# Inherit device configuration
$(call inherit-product, device/lenovo/sycamore/device.mk)

# Inherit common LineageOS tablet configuration
$(call inherit-product, vendor/lineage/config/common_full_tablet_wifionly.mk)

# Product identity
PRODUCT_NAME := lineage_sycamore
PRODUCT_DEVICE := sycamore
PRODUCT_MANUFACTURER := LENOVO
PRODUCT_BRAND := Lenovo
PRODUCT_MODEL := TB336ZU

PRODUCT_GMS_CLIENTID_BASE := android-lenovo

# Build fingerprint & description overrides
PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="TB336ZU-user 15 AP3A.240905.015.A2 251105_541 release-keys" \
    BuildFingerprint=Lenovo/TB336ZU/TB336ZU:15/AP3A.240905.015.A2/251105_541:user/release-keys
