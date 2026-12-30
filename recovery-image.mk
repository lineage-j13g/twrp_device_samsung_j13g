j13g_tree := device/samsung/j13g
j13g_kernel_inputs := $(shell find -H $(TARGET_KERNEL_SOURCE) \( -name .git -o -name Documentation \) -prune -o -type f -print | LC_ALL=C sort)
j13g_cross_compile := $(KERNEL_TOOLCHAIN)/$(TARGET_KERNEL_CROSS_COMPILE_PREFIX)
# Keep Kati targets under PRODUCT_OUT. Only Kbuild needs an absolute O= after make -C.
j13g_kernel_out := $(PRODUCT_OUT)/obj/TWRP_KERNEL_OBJ
j13g_dtbtool := $(PRODUCT_OUT)/obj/dtbToolCM
j13g_dt_image := $(PRODUCT_OUT)/dt.img
j13g_dtb_dir := $(PRODUCT_OUT)/obj/TWRP_DTBS
j13g_dtc := $(j13g_kernel_out)/scripts/dtc/dtc

j13g_kernel_make := PATH="/usr/bin:/bin:$$PATH" /usr/bin/make -C "$(abspath $(TARGET_KERNEL_SOURCE))" O="$(abspath $(j13g_kernel_out))" ARCH=$(TARGET_ARCH) CROSS_COMPILE="$(j13g_cross_compile)"
j13g_kernel_config := $(j13g_kernel_out)/.config
j13g_defconfig := $(TARGET_KERNEL_SOURCE)/arch/$(TARGET_ARCH)/configs/$(TARGET_KERNEL_CONFIG)

$(j13g_kernel_config): $(j13g_defconfig) $(j13g_tree)/BoardConfig.mk $(j13g_tree)/recovery-image.mk $(TARGET_KERNEL_SOURCE)/scripts/config
	$(hide) mkdir -p "$(j13g_kernel_out)"
	$(hide) $(j13g_kernel_make) $(TARGET_KERNEL_CONFIG)
	$(hide) $(TARGET_KERNEL_SOURCE)/scripts/config --file "$@" \
	    --enable EROFS_FS --enable EROFS_FS_ZIP --enable RD_LZMA --enable KERNEL_LZMA --disable KERNEL_GZIP \
	    --set-str CMDLINE '$(J13G_RECOVERY_KERNEL_CMDLINE)'
	$(hide) $(j13g_kernel_make) olddefconfig
	$(hide) grep -qx 'CONFIG_EROFS_FS=y' "$@"
	$(hide) grep -qx 'CONFIG_EROFS_FS_ZIP=y' "$@"
	$(hide) grep -qx 'CONFIG_USB_CONFIGFS_F_FS=y' "$@"
	$(hide) grep -qx 'CONFIG_QUOTA=y' "$@"
	$(hide) grep -qx 'CONFIG_BLK_DEV_RAM=y' "$@"
	$(hide) grep -qx 'CONFIG_RD_LZMA=y' "$@"
	$(hide) grep -qx 'CONFIG_KERNEL_LZMA=y' "$@"

$(INSTALLED_KERNEL_TARGET): $(j13g_kernel_config) $(j13g_kernel_inputs) $(j13g_cross_compile)gcc
	$(call pretty,"Building J1 recovery kernel and device trees")
	$(hide) $(j13g_kernel_make) -j$(if $(JOBS),$(JOBS),$$(/usr/bin/nproc)) zImage dtbs
	$(hide) cp "$(j13g_kernel_out)/arch/$(TARGET_ARCH)/boot/zImage" "$@"

$(j13g_dtbtool): $(j13g_tree)/tools/dtbtool.c
	$(hide) mkdir -p $(dir $@)
	$(hide) PATH="/usr/bin:/bin:$$PATH" /usr/bin/cc -O2 "$<" -o "$@"

# S-Boot adds its command line and memory sizes to a tree in place: leave room.
$(j13g_dt_image): $(INSTALLED_KERNEL_TARGET) $(j13g_dtbtool)
	$(hide) rm -rf "$(j13g_dtb_dir)" && mkdir -p "$(j13g_dtb_dir)"
	$(hide) set -e; for dtb in $(j13g_kernel_out)/arch/$(TARGET_ARCH)/boot/dts/sprd-sc7727s-samsung-wvga-*.dtb; do \
	    $(j13g_dtc) -q -I dtb -O dtb -p 8192 -o "$(j13g_dtb_dir)/$$(basename "$$dtb")" "$$dtb"; done
	$(hide) test "$$(ls "$(j13g_dtb_dir)" | wc -l)" = $(J13G_RECOVERY_DTBS)
	$(hide) $(j13g_dtbtool) -o $@ -s $(BOARD_KERNEL_PAGESIZE) -p "$(dir $(j13g_dtc))" "$(j13g_dtb_dir)/"
	$(hide) test -s $@

BOARD_RECOVERY_MKBOOTIMG_ARGS += --dt $(j13g_dt_image)

$(INSTALLED_RECOVERYIMAGE_TARGET): $(recoveryimage-deps) $(j13g_dt_image) $(j13g_tree)/tools/mkbootimg-legacy.py
	$(call pretty,"Target J1 recovery image: $@")
	$(hide) $(call build-recoveryimage-target,$@,$(recovery_kernel))
