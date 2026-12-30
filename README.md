# TWRP 3.7.0-11.0 for Samsung Galaxy J1 3G

Experimental recovery tree for the SM-J100H and SM-J100H/DS (`j13g`), on Linux 4.19 LTS. It uses the `android-4.19` branch of the J1 kernel and seven recovery mount points for system, data, cache, EFS, boot, recovery, and a FAT microSD card.

## Build

Use an x86-64 Linux host with enough space for the Android 11 recovery sources and the normal Android build prerequisites. The kernel step also needs `gcc-arm-linux-gnueabi`, `bc`, `bison`, `flex`, `lzma` (provided by `xz-utils` on Debian and Ubuntu), a host C compiler, and GNU Make. Set `TREE` to the absolute path of this checkout. Run these commands in a dedicated Android recovery source directory.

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

`BoardConfig.mk` selects `sprd_sc7727s_defconfig`. `recovery-image.mk` applies the recovery settings and builds the kernel and all four device trees as part of `recoveryimage`. The compiler is the host's `arm-linux-gnueabi-gcc`; GCC 13.3 is the tested version, and the old GCC 4.7 prebuilt is no longer fetched. Kernel and recovery ramdisk are compressed with LZMA. S-Boot ignores the command line in the image, so the one that counts is built into the kernel.

Wi-Fi, Bluetooth, GPS, GPU and video drivers are modules. Recovery does not need them and the image does not contain them.

The packer uses 2 KiB pages, kernel address `0x8000`, ramdisk address `0x01000000`, tags address `0x100`, and the four J1 device trees in a separate legacy Spreadtrum table. S-Boot edits the chosen tree in place, so each one is padded with 8 KiB of free space. It rejects images over **16,777,216 bytes**, including the Samsung footer. Encrypted backups, exFAT, Bash, Nano and timezone data are omitted. Data decryption is outside this minimal configuration.

The SPRD table builder comes from `lineage-j13g/android_device_samsung_scx35-common`. The legacy boot image writer comes from `LineageOS/android_system_core` at `6d27634866be5b646a8cea1f9abeae902fd831e5`. Both files retain their upstream license notices.

## Verification status

Kernel `4.19.325` with TWRP 3.7.0_11-0 runs on a phone: picture, touch, keys,
ADB, SD card, internal storage, backup, restore, wiping, ROM installation,
battery and charging.

`recovery-image.mk` and the packer of this version were run outside the
Android build, with that TWRP's files as the ramdisk. The result is 11.5 MB,
and it reaches TWRP's main menu in the emulator with the ADB gadget bound. A
full build of TWRP's userspace against this tree is left to the builder: MTP has been
tested in the emulator up to the gadget (a stand-in for TWRP's program, 4EE2 with
both interfaces configured, switching between ADB and MTP), not with a computer.
Restarting into recovery and Android, and mounting a data partition with quota,
were tested in the emulator with this tree's files.

## System partition

The [LineageOS 19.1 J13G recovery fstab](https://github.com/lineage-j13g/android_device_samsung_j13g/blob/892dae9267aa/rootdir/recovery.fstab)
lists ext4 first and EROFS second on the same system block device.
TWRP merges the two v2 entries and uses libblkid to detect the installed
filesystem. Both entries request read-only mounts. EROFS cannot be remounted
writable. Installing an EROFS ROM requires a complete system image. Changing
the fstab does not convert an existing ext4 installation.

The 4.19 kernel reads EROFS with LZ4 in the old layout
(`mkfs.erofs -E legacy-compress`), as the 3.10 kernel did. The build checks
that both are built in. 4.19 has no exFAT driver.

On device, mount System in TWRP and run `adb shell cat /proc/mounts`.
Look for `/system_root` with the installed filesystem type and the `ro`
option. No format or wipe is needed for this check.

## Recovery controls

Advanced Wipe lists System separately. **Wiping System removes Android.**
For EROFS, the confirmed wipe creates an empty ext4 filesystem. Install a
complete ROM before rebooting to Android. Factory Reset does not select
System. To check the menu safely, open Advanced Wipe and go back without
swiping.

The status bar reads the CPU sensor from thermal zone 1. Zone 0 is the
battery. The Reboot menu retains Download Mode and hides
Bootloader. Pressing the built-in Home key on the Install page should
return to the main menu. External keyboards keep their normal Home key.

## USB and ADB

Run `sh device/samsung/j13g/apply-patches.sh` after sync in a dedicated
TWRP checkout. It patches the recovery UI for Home and System wipes, and
patches TeamWin Android 11's `system/core/adb` with blocking FunctionFS
transfers. Repeating the command on an already patched checkout is safe.
Linux 4.19 has no `android_usb` class: the SC8830 recovery init file switches
TWRP to configfs, names the USB controller and selects the blocking
transfers. **Without these properties there is no ADB.** 4.19 supports
asynchronous FunctionFS too, but only the blocking variant has been tried on
a phone. TWRP still manages the USB gadget, FunctionFS mount and daemon
lifecycle.

MTP shows the internal storage and the microSD card on the computer while ADB
keeps working. TWRP's program does the work; the SC8830 recovery init file has
the gadget part of it that TWRP's own `init.rc` lacks for configfs. It can be
switched off under Mount, "Disable MTP".

## Restarting into recovery

Android's `init` refuses `reboot recovery` when it finds no `misc` partition to
leave a note in, and then only TWRP's interface starts again. This phone has no
such partition: its boot loader reads a register that the kernel sets.
`recovery.fstab` therefore names a RAM disk as `misc`. `init` reads that file
too and drops all of it at the first line in TWRP's own format, so those lines
are in `twrp.flags`.

## Data

Android 9 turns on the `quota` feature of the data partition. A kernel without
`CONFIG_QUOTA` cannot mount such a partition for writing ("failed to mount
/data"). The build checks that it is built in. Encrypted data is not supported.

Ported from [J13G ADB](https://github.com/lineage-j13g/android_device_samsung_j13g/tree/892dae9267aa/patches/packages_modules_adb)
and [SCX35 recovery init](https://github.com/lineage-j13g/android_device_samsung_scx35-common/blob/40d666f179a9/rootdir/init.recovery.sc8830.rc).

On hardware, check `adb devices`, run `adb shell getprop sys.usb.ffs.aio_compat`
(expect `true`), then unplug and reconnect. Enter ADB Sideload in TWRP,
verify the host reports `sideload`, cancel and confirm the shell returns.
