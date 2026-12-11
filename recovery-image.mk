# The Android 11 build assembles the ramdisk. Pack it with the J1 legacy DT table.
$(INSTALLED_RECOVERYIMAGE_TARGET): $(recoveryimage-deps) device/samsung/j13g/prebuilt/dt.img device/samsung/j13g/tools/mkbootimg-legacy.py
	$(call pretty,"Target J1 recovery image: $@")
	$(hide) $(call build-recoveryimage-target,$@,$(recovery_kernel))
