# TWRP 3.7.0-11.0 for Samsung Galaxy J1 3G

Experimental recovery tree for the SM-J100H and SM-J100H/DS (`j13g`). It uses the J1's ARM kernel and seven recovery mount points for system, data, cache, EFS, boot, recovery, and a FAT microSD card.

## Build

Use an x86-64 Linux host with enough space for the Android 11 recovery sources and the normal Android build prerequisites. The kernel step also needs `bc`, `lzma` (provided by `xz-utils` on Debian and Ubuntu), a host C compiler, and GNU Make. Set `TREE` to the absolute path of this checkout. Run these commands in a dedicated Android recovery source directory.

```sh
repo init -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git \
  -b 48a1ac925fb112f09cfa6313932726b20125170d \
  --manifest-upstream-branch twrp-11 --depth=1 --no-clone-bundle
mkdir -p .repo/local_manifests device/samsung/j13g
cp "$TREE/j13g-twrp.xml" .repo/local_manifests/
git -C "$TREE" archive HEAD | tar -x -C device/samsung/j13g
repo sync -c -j8 --fail-fast
sh device/samsung/j13g/apply-patches.sh

source build/envsetup.sh
lunch twrp_j13g-eng
m recoveryimage
```

The manifest uses the upstream `twrp-11` manifest branch and pins TeamWin recovery to the Android 11 revision that declares `3.7.0_11`. The output is `out/target/product/j13g/recovery.img`.

`BoardConfig.mk` selects `cyanogenmod_j13g_defconfig` from the pinned kernel. `recovery-image.mk` applies the recovery settings and builds the kernel and all four device trees as part of `recoveryimage`. It uses LZMA compression for both the kernel and the recovery ramdisk. The `eng` product requests permissive SELinux in both the boot image command line and the recovery kernel's fallback arguments. The ordinary LineageOS kernel configuration lives in its original tree.

The packer uses 2 KiB pages, kernel address `0x8000`, ramdisk address `0x01000000`, tags address `0x100`, and the four J1 device trees in a separate legacy Spreadtrum table. It rejects images over **16,777,216 bytes**, including the Samsung footer. MTP, encrypted backups, exFAT, Bash, Nano and timezone data are omitted. Data decryption is outside this minimal configuration.

The SPRD table builder comes from `lineage-j13g/android_device_samsung_scx35-common`. The legacy boot image writer comes from `LineageOS/android_system_core` at `6d27634866be5b646a8cea1f9abeae902fd831e5`. Both files retain their upstream license notices.

## Verification status

The full TWRP userspace build and handset boot require separate verification. The local packaging tests use a synthetic ramdisk. An image from that test is unsuitable for flashing.

With J13G kernel `48e0e577466f` and GCC 4.7, the LZMA kernel measured
3,794,632 bytes and the four-DTB table measured 223,232 bytes. The packer
accepted a synthetic ramdisk of 12,754,944 bytes and rejected one byte
more. A host build of TWRP's libblkid identified both an ext4 sample and
a legacy LZ4HC EROFS sample. Mounting on the handset remains untested.

## System partition

The [LineageOS 19.1 J13G recovery fstab](https://github.com/lineage-j13g/android_device_samsung_j13g/blob/892dae9267aa/rootdir/recovery.fstab)
lists ext4 first and EROFS second on the same system block device.
TWRP merges the two v2 entries and uses libblkid to detect the installed
filesystem. Both entries request read-only mounts. EROFS cannot be remounted
writable. Installing an EROFS ROM requires a complete system image. Changing
the fstab does not convert an existing ext4 installation.

Use the J13G `lineage-19.1` kernel pinned in `j13g-twrp.xml` for the
EROFS backport and legacy LZ4 compression support. For an existing checkout,
refresh the local manifest before syncing. When the kernel provides EROFS,
the build checks that the driver and compression support are built in.
GitHub Actions clones the `lineage-19.1` kernel branch separately. Older
`lineage-16.0` kernels can only mount ext4 system images.

On device, mount System in TWRP and run `adb shell cat /proc/mounts`.
Look for `/system_root` with the installed filesystem type and the `ro`
option. No format or wipe is needed for this check.

## Recovery controls

Advanced Wipe lists System separately. **Wiping System removes Android.**
For EROFS, the confirmed wipe creates an empty ext4 filesystem. Install a
complete ROM before rebooting to Android. Factory Reset does not select
System. To check the menu safely, open Advanced Wipe and go back without
swiping.

The status bar reads the J13G CPU sensor from thermal zone 1
(`sprd_thermal_zone0`). The Reboot menu retains Download Mode and hides
Bootloader. Pressing the built-in Home key on the Install page should
return to the main menu. External keyboards keep their normal Home key.

## USB and ADB

Run `sh device/samsung/j13g/apply-patches.sh` after sync in a dedicated
TWRP checkout. It patches the recovery UI for Home and System wipes, and
patches TeamWin Android 11's `system/core/adb` for the
J1 kernel, which lacks asynchronous FunctionFS I/O. Repeating the command
on an already patched checkout is safe. The SC8830 recovery init file
selects blocking transfers for adbd and sideload. TWRP still manages
the USB gadget, FunctionFS mount and daemon lifecycle. MTP stays disabled.

Ported from [J13G ADB](https://github.com/lineage-j13g/android_device_samsung_j13g/tree/892dae9267aa/patches/packages_modules_adb)
and [SCX35 recovery init](https://github.com/lineage-j13g/android_device_samsung_scx35-common/blob/40d666f179a9/rootdir/init.recovery.sc8830.rc).

On hardware, check `adb devices`, run `adb shell getprop sys.usb.ffs.aio_compat`
(expect `true`), then unplug and reconnect. Enter ADB Sideload in TWRP,
verify the host reports `sideload`, cancel and confirm the shell returns.
