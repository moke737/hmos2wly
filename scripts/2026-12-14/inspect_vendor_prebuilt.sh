#!/bin/bash
set -uo pipefail
M=/root/op16-mods

echo "=== vendor 结构 ==="
ls "$M/vendor" 2>/dev/null
echo
echo "=== vendor/oplus/kernel/prebuilt ==="
ls "$M/vendor/oplus/kernel/prebuilt" 2>/dev/null | head -20
echo
echo "=== vendorsetup.sh ==="
head -60 "$M/vendor/oplus/kernel/prebuilt/vendorsetup.sh" 2>/dev/null

echo
echo "=== prepare_vendor.sh 存在吗 ==="
ls -l "$M/kernel_platform/build/android/prepare_vendor.sh" 2>/dev/null
head -40 "$M/kernel_platform/build/android/prepare_vendor.sh" 2>/dev/null

echo
echo "=== 有没有 prebuilts 工具链 ==="
find "$M" -maxdepth 4 -type d -name 'prebuilts' 2>/dev/null | head -5
find "$M" -maxdepth 5 -type d -name 'clang*' 2>/dev/null | head -5
