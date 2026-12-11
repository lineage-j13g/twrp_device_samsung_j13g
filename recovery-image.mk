j13g_tree := device/samsung/j13g
j13g_kernel_source := kernel/samsung/j13g
j13g_kernel_inputs := $(shell find -H $(j13g_kernel_source) \( -name .git -o -name Documentation \) -prune -o -type f -print | LC_ALL=C sort)
j13g_cross_compile := $(abspath prebuilts/gcc/linux-x86/arm/arm-eabi-4.7/bin/arm-eabi-)
j13g_kernel_out := $(abspath $(PRODUCT_OUT)/obj/TWRP_KERNEL_OBJ)
j13g_dtbtool := $(PRODUCT_OUT)/obj/dtbToolCM
j13g_dt_image := $(PRODUCT_OUT)/dt.img

$(INSTALLED_KERNEL_TARGET): $(j13g_kernel_inputs) $(j13g_cross_compile)gcc $(j13g_tree)/tools/build-kernel.sh
	$(call pretty,"Building J1 recovery kernel and device trees")
	$(hide) bash $(j13g_tree)/tools/build-kernel.sh "$(abspath $(j13g_kernel_source))" "$(j13g_cross_compile)" "$(j13g_kernel_out)" "$(abspath $@)"

$(j13g_dtbtool): $(j13g_tree)/tools/dtbtool.c
	$(hide) mkdir -p $(dir $@)
	$(hide) /usr/bin/cc -O2 $< -o $@

$(j13g_dt_image): $(INSTALLED_KERNEL_TARGET) $(j13g_dtbtool)
	$(hide) $(j13g_dtbtool) -o $@ -s $(BOARD_KERNEL_PAGESIZE) -p "$(j13g_kernel_out)/scripts/dtc/" "$(j13g_kernel_out)/arch/arm/boot/dts/"
	$(hide) test -s $@

BOARD_RECOVERY_MKBOOTIMG_ARGS += --dt $(j13g_dt_image)

$(INSTALLED_RECOVERYIMAGE_TARGET): $(recoveryimage-deps) $(j13g_dt_image) $(j13g_tree)/tools/mkbootimg-legacy.py
	$(call pretty,"Target J1 recovery image: $@")
	$(hide) $(call build-recoveryimage-target,$@,$(recovery_kernel))
