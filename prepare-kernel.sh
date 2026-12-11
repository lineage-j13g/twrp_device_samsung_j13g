#!/usr/bin/env bash
set -euo pipefail

device="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
top="$(cd "$device/../../.." && pwd)"
kernel="$top/kernel/samsung/j13g"
toolchain="$top/prebuilts/gcc/linux-x86/arm/arm-eabi-4.7/bin/arm-eabi-"
build="$top/out/twrp-j13g-kernel"
jobs="${JOBS:-$(nproc)}"

mkdir -p "$build" "$device/prebuilt"
kernel_make=(make -C "$kernel" O="$build" ARCH=arm CROSS_COMPILE="$toolchain")
"${kernel_make[@]}" cyanogenmod_j13g_defconfig
"$kernel/scripts/config" --file "$build/.config" \
    --enable RD_LZMA --enable KERNEL_XZ --disable KERNEL_GZIP \
    --set-str CMDLINE 'androidboot.hardware=sc8830 androidboot.selinux=permissive'
"${kernel_make[@]}" olddefconfig
grep -qx 'CONFIG_RD_LZMA=y' "$build/.config"
grep -qx 'CONFIG_KERNEL_XZ=y' "$build/.config"
"${kernel_make[@]}" -j"$jobs" zImage dtbs

cc -O2 "$device/tools/dtbtool.c" -o "$build/dtbToolCM"
"$build/dtbToolCM" -o "$build/dt.img" -s 2048 -p "$build/scripts/dtc/" "$build/arch/arm/boot/dts/"
cp "$build/dt.img" "$device/prebuilt/dt.img"
cp "$build/arch/arm/boot/zImage" "$device/prebuilt/zImage"
