#!/usr/bin/env bash
set -euo pipefail

kernel="$1"
toolchain="$2"
build="$3"
image="$4"
# Kbuild 3.10 uses the host C compiler, bc, and the host lzma utility.
export PATH="/usr/bin:/bin:$PATH"
jobs="${JOBS:-$(nproc)}"
mkdir -p "$build"
kernel_make=(make -C "$kernel" O="$build" ARCH=arm CROSS_COMPILE="$toolchain")
"${kernel_make[@]}" cyanogenmod_j13g_defconfig
"$kernel/scripts/config" --file "$build/.config" \
    --enable RD_LZMA --enable KERNEL_LZMA --disable KERNEL_GZIP \
    --set-str CMDLINE 'androidboot.hardware=sc8830 androidboot.selinux=permissive'
"${kernel_make[@]}" olddefconfig
grep -qx 'CONFIG_RD_LZMA=y' "$build/.config"
grep -qx 'CONFIG_KERNEL_LZMA=y' "$build/.config"
"${kernel_make[@]}" -j"$jobs" zImage dtbs
cp "$build/arch/arm/boot/zImage" "$image"
