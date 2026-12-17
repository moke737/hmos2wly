#!/bin/bash
# Assemble a buildable platform from the two official OnePlus OSS repos:
#   common/ = android_kernel_common_oneplus_sm8450 (GKI tree, complete)
#   build/, oplus/, qcom/ = from modules_and_devicetree
# The oplus vendor kernel sources are NOT public (prebuilt/ is empty), so we build
# the GKI tree alone and ship our own modules in vendor_boot.
set -uo pipefail
KP=/root/kp16
SRC=/root/op16-kernel
MODS=/root/op16-mods/kernel_platform

echo "=== 1. 建立平台目录 ==="
rm -rf "$KP"
mkdir -p "$KP/kernel_platform"

echo "=== 2. common = GKI 内核树 ==="
cp -a "$SRC" "$KP/kernel_platform/common"
echo "   common: $(du -sh "$KP/kernel_platform/common" | cut -f1)"

echo "=== 3. build / oplus / qcom（构建系统）==="
for d in build oplus qcom; do
	if [ -d "$MODS/$d" ]; then
		cp -a "$MODS/$d" "$KP/kernel_platform/$d"
		echo "   $d: $(du -sh "$KP/kernel_platform/$d" | cut -f1)"
	fi
done

echo "=== 4. vendor（oplus/qcom 配置）==="
cp -a /root/op16-mods/vendor "$KP/vendor" 2>/dev/null || true
echo "   vendor: $(du -sh "$KP/vendor" 2>/dev/null | cut -f1)"

echo "=== 5. 平台结构 ==="
ls "$KP/kernel_platform"
echo
echo "=== 6. oplus 配置片段 ==="
ls "$KP/kernel_platform/oplus/config" 2>/dev/null | head -10
echo
echo "=== 7. common 树版本 ==="
grep -E '^(VERSION|PATCHLEVEL|SUBLEVEL)' "$KP/kernel_platform/common/Makefile" | head -3
echo ASSEMBLED
