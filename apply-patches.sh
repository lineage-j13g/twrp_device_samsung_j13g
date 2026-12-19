#!/bin/sh
# Run after repo sync, before the Android build reads the patched sources.
set -eu
device_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
top="$device_dir/../../.."

apply_patch() {
    repo="$top/$1"
    patch="$device_dir/patches/$2"
    if git -C "$repo" apply --reverse --check "$patch" 2>/dev/null; then
        echo "$2 already applied"
    else
        git -C "$repo" apply --check "$patch"
        git -C "$repo" apply "$patch"
    fi
}

apply_patch system/core legacy-ffs.patch
apply_patch bootable/recovery j13g-recovery.patch
