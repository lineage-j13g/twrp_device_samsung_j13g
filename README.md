# TWRP 3.7.0-11.0 for Samsung Galaxy J1 3G

Experimental recovery tree for the SM-J100H and SM-J100H/DS (`j13g`). It uses the J1's ARM kernel and seven recovery fstab entries for system, data, cache, EFS, boot, recovery, and a FAT microSD card.

## Build

Use an x86-64 Linux host with enough space for the Android 11 recovery sources and the normal Android build prerequisites. The kernel step also needs `bc`, `xz`, a host C compiler, and GNU Make. Set `TREE` to the absolute path of this checkout. Run these commands in a dedicated Android recovery source directory.

```sh
repo init -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git \
  -b 48a1ac925fb112f09cfa6313932726b20125170d \
  --manifest-upstream-branch twrp-11 --depth=1 --no-clone-bundle
mkdir -p .repo/local_manifests device/samsung/j13g
cp "$TREE/j13g-twrp.xml" .repo/local_manifests/
git -C "$TREE" archive HEAD | tar -x -C device/samsung/j13g
repo sync -c -j8 --fail-fast

device/samsung/j13g/prepare-kernel.sh
source build/envsetup.sh
lunch twrp_j13g-eng
m recoveryimage
```

The manifest uses the upstream `twrp-11` manifest branch and pins TeamWin recovery to the Android 11 revision that declares `3.7.0_11`. The output is `out/target/product/j13g/recovery.img`.

The recovery-only kernel configuration enables LZMA ramdisk decompression and uses XZ to compress the kernel. The `eng` product requests permissive SELinux in both the boot image command line and the recovery kernel's fallback arguments. The ordinary LineageOS kernel configuration lives in its original tree.

The packer uses 2 KiB pages, kernel address `0x8000`, ramdisk address `0x01000000`, tags address `0x100`, and the four J1 device trees in a separate legacy Spreadtrum table. It rejects images over **16,777,216 bytes**, including the Samsung footer. MTP, encrypted backups, exFAT, Bash, Nano and timezone data are omitted. Data decryption is outside this minimal configuration.

The SPRD table builder comes from `lineage-j13g/android_device_samsung_scx35-common`. The legacy boot image writer comes from `LineageOS/android_system_core` at `6d27634866be5b646a8cea1f9abeae902fd831e5`. Both files retain their upstream license notices.

## Verification status

The full TWRP userspace build and handset boot require separate verification. The local packaging tests use a synthetic ramdisk. An image from that test is unsuitable for flashing.

The pinned kernel built with GCC 4.7. The test image packaged all four J1 DTBs and verified the boot header, permissive argument, and footer. The 3,370,520-byte kernel leaves **13,178,880 bytes** for the compressed ramdisk at the selected alignment. A synthetic payload at that limit passed and a payload one byte larger was rejected. The complete TWRP ramdisk size is still unmeasured.
