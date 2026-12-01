# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base.mk)

# Inherit from sycamore device
$(call inherit-product, device/lenovo/sycamore/device.mk)

# Inherit some common Lineage stuff (TB336ZU supports 5G/VoiceCall, so use phone config)
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

PRODUCT_NAME := lineage_sycamore
PRODUCT_DEVICE := sycamore
PRODUCT_MANUFACTURER := Lenovo
PRODUCT_BRAND := Lenovo
PRODUCT_MODEL := Lenovo TB336ZU

PRODUCT_CHARACTERISTICS := tablet
PRODUCT_GMS_CLIENTID_BASE := android-lenovo

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="TB336ZU-user 15 AP3A.240905.015.A2 release-keys" \
    BuildFingerprint=Lenovo/TB336ZU/sycamore:15/AP3A.240905.015.A2/ZUI_17.0:user/release-keys

