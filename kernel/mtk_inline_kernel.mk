MTK_KERNEL_SRC := kernel-5.15
MTK_KERNEL_OUT := $(TARGET_OUT_INTERMEDIATES)/KERNEL_OBJ/kernel-5.15
MTK_MODULES_STAGING := $(TARGET_OUT_INTERMEDIATES)/KERNEL_OBJ/staging
MTK_CLANG_BIN := prebuilts/clang/host/linux-x86/clang-r450784d/bin
MTK_BUILD_TOOLS := prebuilts/build-tools/path/linux-x86:prebuilts/build-tools/linux-x86/bin:kernel/prebuilts/kernel-build-tools/linux-x86/bin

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
	PATH="$(MTK_BUILD_TOOLS):$(MTK_CLANG_BIN):$(MTK_KERNEL_OUT)/host_tools:$$PATH" \
	$(MAKE) -j$$(nproc) -C $(MTK_KERNEL_SRC) O=$(abspath $(MTK_KERNEL_OUT)) \
		ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- LLVM=1 LLVM_IAS=1 DEPMOD=depmod \
		gki_defconfig mgk_64_k515_defconfig entry_level.config userdebug.config
	$(MTK_KERNEL_SRC)/scripts/config --file $(MTK_KERNEL_OUT)/.config \
		--disable LTO --disable LTO_CLANG --disable LTO_CLANG_THIN --disable LTO_CLANG_FULL --enable LTO_NONE
	PATH="$(MTK_BUILD_TOOLS):$(MTK_CLANG_BIN):$(MTK_KERNEL_OUT)/host_tools:$$PATH" \
	$(MAKE) -j$$(nproc) -C $(MTK_KERNEL_SRC) O=$(abspath $(MTK_KERNEL_OUT)) \
		ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- LLVM=1 LLVM_IAS=1 DEPMOD=depmod \
		olddefconfig all Image.lz4 modules_install INSTALL_MOD_PATH=$(abspath $(MTK_MODULES_STAGING))
	@for mod in $(MTK_VENDOR_KERNEL_MODULES); do \
		if [ -d "$$mod" ] && { [ -f "$$mod/Kbuild" ] || [ -f "$$mod/Makefile" ]; }; then \
			PATH="$(MTK_BUILD_TOOLS):$(MTK_CLANG_BIN):$(MTK_KERNEL_OUT)/host_tools:$$PATH" \
			$(MAKE) -j$$(nproc) -C $(MTK_KERNEL_SRC) O=$(abspath $(MTK_KERNEL_OUT)) \
				M="$$(pwd)/$$mod" KERNEL_SRC="$$(pwd)/$(MTK_KERNEL_SRC)" \
				ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- LLVM=1 LLVM_IAS=1 DEPMOD=depmod modules && \
			PATH="$(MTK_BUILD_TOOLS):$(MTK_CLANG_BIN):$(MTK_KERNEL_OUT)/host_tools:$$PATH" \
			$(MAKE) -j$$(nproc) -C $(MTK_KERNEL_SRC) O=$(abspath $(MTK_KERNEL_OUT)) \
				M="$$(pwd)/$$mod" KERNEL_SRC="$$(pwd)/$(MTK_KERNEL_SRC)" \
				ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- LLVM=1 LLVM_IAS=1 DEPMOD=depmod \
				modules_install INSTALL_MOD_PATH=$(abspath $(MTK_MODULES_STAGING)) INSTALL_MOD_DIR="extra/$$mod"; \
		else \
			echo "Skipping missing or non-kbuild module: $$mod"; \
		fi; \
	done
	

