DEVICE_PATH := device/samsung/j13g

TARGET_ARCH := arm
TARGET_ARCH_VARIANT := armv7-a-neon
TARGET_CPU_VARIANT := cortex-a7
TARGET_CPU_ABI := armeabi-v7a
TARGET_CPU_ABI2 := armeabi
TARGET_BOARD_PLATFORM := sc8830
TARGET_BOOTLOADER_BOARD_NAME := SC7727S
TARGET_NO_BOOTLOADER := true
# The recovery image rule builds the kernel and its separate SPRD table together.
TARGET_NO_KERNEL_OVERRIDE := true

BOARD_BOOTIMAGE_PARTITION_SIZE := 16777216
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 16777216
BOARD_FLASH_BLOCK_SIZE := 131072
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_USERIMAGES_USE_EXT4 := true

TARGET_KERNEL_SOURCE := kernel/samsung/j13g
TARGET_KERNEL_CONFIG := cyanogenmod_j13g_defconfig
TARGET_KERNEL_CROSS_COMPILE_PREFIX := arm-eabi-
KERNEL_TOOLCHAIN := $(abspath prebuilts/gcc/linux-x86/arm/arm-eabi-4.7/bin)
J13G_RECOVERY_KERNEL_CMDLINE := androidboot.hardware=sc8830 androidboot.selinux=permissive

BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_KERNEL_CMDLINE := console=ttyS1,115200n8 $(J13G_RECOVERY_KERNEL_CMDLINE)
BOARD_MKBOOTIMG_ARGS := --kernel_offset 0x00008000 --ramdisk_offset 0x01000000 --tags_offset 0x00000100
BOARD_CUSTOM_MKBOOTIMG := $(DEVICE_PATH)/tools/pack-recovery.py
BOARD_CUSTOM_BOOTIMG_MK := $(DEVICE_PATH)/recovery-image.mk
BOARD_RAMDISK_USE_LZMA := true

TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery.fstab
TARGET_RECOVERY_PIXEL_FORMAT := "RGBX_8888"
RECOVERY_VARIANT := twrp
TW_THEME := portrait_mdpi
TW_HAS_DOWNLOAD_MODE := true
TW_NO_REBOOT_BOOTLOADER := true
# sprd_thermal_zone0 reports whole degrees Celsius. Zone 0 is the fuel gauge.
TW_CUSTOM_CPU_TEMP_PATH := /sys/class/thermal/thermal_zone1/temp
TW_BRIGHTNESS_PATH := /sys/class/backlight/panel/brightness
TW_EXCLUDE_MTP := true
TW_EXCLUDE_APEX := true
TW_EXCLUDE_NANO := true
TW_EXCLUDE_BASH := true
TW_EXCLUDE_TZDATA := true
# Leave TW_EXCLUDE_ENCRYPTED_BACKUPS unset. TeamWin android-11 links
# libopenaes for any nonempty value but skips building it for true.
TW_NO_EXFAT := true
