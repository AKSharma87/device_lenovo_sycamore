MTK_KERNEL_SRC := kernel-5.15
MTK_KERNEL_OUT := $(TARGET_OUT_INTERMEDIATES)/KERNEL_OBJ/kernel-5.15
MTK_MODULES_STAGING := $(TARGET_OUT_INTERMEDIATES)/KERNEL_OBJ/staging
MTK_CLANG_BIN := prebuilts/clang/host/linux-x86/clang-r450784d/bin
MTK_BUILD_TOOLS := prebuilts/build-tools/path/linux-x86:prebuilts/build-tools/linux-x86/bin:kernel/prebuilts/kernel-build-tools/linux-x86/bin

MTK_KERNEL_ENV := PATH="$(MTK_BUILD_TOOLS):$(MTK_CLANG_BIN):$(MTK_KERNEL_OUT)/host_tools:$$PATH"
MTK_KERNEL_MAKE_ARGS := \
	ARCH=arm64 \
	LLVM=1 \
	LLVM_IAS=1 \
	DEPMOD=depmod

MTK_KERNEL_CONFIG_FRAGMENTS := entry_level.config
ifneq ($(TARGET_BUILD_VARIANT),user)
MTK_KERNEL_CONFIG_FRAGMENTS += userdebug.config
endif

MTK_VENDOR_KERNEL_MODULES := \
	vendor/mediatek/kernel_modules/met_drv_v3 \
	vendor/mediatek/kernel_modules/connectivity/common \
	vendor/mediatek/kernel_modules/connectivity/conninfra \
	vendor/mediatek/kernel_modules/connectivity/connfem \
	vendor/mediatek/kernel_modules/connectivity/gps/gps_stp \
	vendor/mediatek/kernel_modules/connectivity/gps/data_link/plat/v010 \
	vendor/mediatek/kernel_modules/connectivity/gps/data_link/plat/v030 \
	vendor/mediatek/kernel_modules/connectivity/gps/data_link/plat/v050 \
	vendor/mediatek/kernel_modules/connectivity/gps/gps_pwr \
	vendor/mediatek/kernel_modules/connectivity/gps/gps_scp \
	vendor/mediatek/kernel_modules/gpu \
	vendor/mediatek/kernel_modules/connectivity/fmradio

.PHONY: mtk_kernel_build
mtk_kernel_build:
	@mkdir -p $(MTK_KERNEL_OUT) $(MTK_MODULES_STAGING)
	$(MTK_KERNEL_ENV) $(MAKE) -j$$(nproc) -C $(MTK_KERNEL_SRC) O=$(abspath $(MTK_KERNEL_OUT)) \
		$(MTK_KERNEL_MAKE_ARGS) \
		gki_defconfig mgk_64_k515_defconfig
	@for frag in $(MTK_KERNEL_CONFIG_FRAGMENTS); do \
		if [ -f "$(MTK_KERNEL_SRC)/arch/arm64/configs/$$frag" ]; then \
			$(MTK_KERNEL_SRC)/scripts/kconfig/merge_config.sh -m -O $(abspath $(MTK_KERNEL_OUT)) \
				$(abspath $(MTK_KERNEL_OUT))/.config $(MTK_KERNEL_SRC)/arch/arm64/configs/$$frag; \
		elif [ -f "$(MTK_KERNEL_SRC)/kernel/configs/$$frag" ]; then \
			$(MTK_KERNEL_SRC)/scripts/kconfig/merge_config.sh -m -O $(abspath $(MTK_KERNEL_OUT)) \
				$(abspath $(MTK_KERNEL_OUT))/.config $(MTK_KERNEL_SRC)/kernel/configs/$$frag; \
		else \
			echo "Skipping missing config fragment: $$frag"; \
		fi; \
	done
	$(MTK_KERNEL_SRC)/scripts/config --file $(MTK_KERNEL_OUT)/.config \
		--disable LTO --disable LTO_CLANG --disable LTO_CLANG_THIN --disable LTO_CLANG_FULL --enable LTO_NONE
	$(MTK_KERNEL_ENV) $(MAKE) -j$$(nproc) -C $(MTK_KERNEL_SRC) O=$(abspath $(MTK_KERNEL_OUT)) \
		$(MTK_KERNEL_MAKE_ARGS) \
		olddefconfig all Image.lz4 modules_install INSTALL_MOD_PATH=$(abspath $(MTK_MODULES_STAGING))
	@for mod in $(MTK_VENDOR_KERNEL_MODULES); do \
		if [ -d "$$mod" ] && { [ -f "$$mod/Kbuild" ] || [ -f "$$mod/Makefile" ]; }; then \
			$(MTK_KERNEL_ENV) $(MAKE) -j$$(nproc) -C $(MTK_KERNEL_SRC) O=$(abspath $(MTK_KERNEL_OUT)) \
				M="$$(pwd)/$$mod" KERNEL_SRC="$$(pwd)/$(MTK_KERNEL_SRC)" \
				$(MTK_KERNEL_MAKE_ARGS) modules && \
			$(MTK_KERNEL_ENV) $(MAKE) -j$$(nproc) -C $(MTK_KERNEL_SRC) O=$(abspath $(MTK_KERNEL_OUT)) \
				M="$$(pwd)/$$mod" KERNEL_SRC="$$(pwd)/$(MTK_KERNEL_SRC)" \
				$(MTK_KERNEL_MAKE_ARGS) \
				modules_install INSTALL_MOD_PATH=$(abspath $(MTK_MODULES_STAGING)) INSTALL_MOD_DIR="extra/$$mod"; \
		else \
			echo "Skipping missing or non-kbuild module: $$mod"; \
		fi; \
	done
	@krel="$$($(MTK_KERNEL_ENV) $(MAKE) -s -C $(MTK_KERNEL_SRC) O=$(abspath $(MTK_KERNEL_OUT)) $(MTK_KERNEL_MAKE_ARGS) kernelrelease)"; \
	if [ -n "$$krel" ] && [ -d "$(abspath $(MTK_MODULES_STAGING))/lib/modules/$$krel" ]; then \
		depmod -b "$(abspath $(MTK_MODULES_STAGING))" "$$krel"; \
	fi
