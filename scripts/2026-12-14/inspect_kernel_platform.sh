#!/bin/bash
set -uo pipefail
K=/root/op16-mods

echo "=== kernel_platform 顶层 ==="
ls "$K/kernel_platform" 2>/dev/null | head -20

echo
echo "=== kernel_platform/common 存在吗 ==="
ls "$K/kernel_platform/common" 2>/dev/null | head -8
echo "  -> $(du -sh "$K/kernel_platform/common" 2>/dev/null | cut -f1)"

echo
echo "=== msm-kernel 存在吗 ==="
ls "$K/kernel_platform/msm-kernel" 2>/dev/null | head -8
echo "  -> $(du -sh "$K/kernel_platform/msm-kernel" 2>/dev/null | cut -f1)"

echo
echo "=== prebuilts（工具链）==="
ls "$K/kernel_platform/prebuilts" 2>/dev/null | head -10
ls "$K/kernel_platform/prebuilts/clang/host/linux-x86" 2>/dev/null | head -5

echo
echo "=== 构建脚本 ==="
ls "$K/kernel_platform"/*.sh "$K/kernel_platform"/build* 2>/dev/null | head -5
ls "$K/kernel_platform/build" 2>/dev/null | head -8

echo
echo "=== vendor 目录 ==="
ls "$K/vendor" 2>/dev/null | head -10

echo
echo "=== 配置目录（msm-kernel 里）==="
ls "$K/kernel_platform/msm-kernel/arch/arm64/configs/vendor/" 2>/dev/null | head -15
find "$K" -maxdepth 5 -name '*negroni*' 2>/dev/null | head -5
