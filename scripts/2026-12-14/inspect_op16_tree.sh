#!/bin/bash
set -uo pipefail
K=/root/op16-kernel

echo "=== 顶层 ==="
ls "$K" | head -30

echo
echo "=== arch/arm64/configs ==="
ls "$K/arch/arm64/configs/" 2>/dev/null | head -20

echo
echo "=== vendor 配置目录 ==="
ls "$K/arch/arm64/configs/vendor/" 2>/dev/null | head -20

echo
echo "=== drivers 里的 oplus/soc ==="
ls "$K/drivers" 2>/dev/null | grep -iE 'oplus|soc|gpu|scsi|clk' | head -10

echo
echo "=== 构建脚本 ==="
ls "$K"/*.sh 2>/dev/null | head -5
ls "$K/build.config"* 2>/dev/null | head -3

echo
echo "=== 有没有 GKI 结构 (kernel_platform) ==="
ls "$K" | grep -iE 'kernel_platform|common|msm' | head -5

echo
echo "=== 检查 arch/arm64/boot/dts 里的 negroni/wly ==="
ls "$K/arch/arm64/boot/dts/vendor/qcom/" 2>/dev/null | grep -iE 'waipio|wly|negroni' | head -10
