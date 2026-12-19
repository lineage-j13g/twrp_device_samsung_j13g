#!/bin/sh
# Run after repo sync, before Soong reads system/core/adb/Android.bp.
set -eu
device_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
core="$device_dir/../../../system/core"
patch="$device_dir/patches/legacy-ffs.patch"

if git -C "$core" apply --reverse --check "$patch" 2>/dev/null; then
    echo "J13G legacy FunctionFS patch already applied"
else
    git -C "$core" apply --check "$patch"
    git -C "$core" apply "$patch"
fi
