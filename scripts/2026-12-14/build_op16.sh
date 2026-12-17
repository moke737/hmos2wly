#!/bin/bash
set -uo pipefail
C=/root/kp16/kernel_platform/common
O=/root/kp16/out

echo "=== 构建前检查 ==="
grep -E '^CONFIG_ARCH_WAIPIO|^CONFIG_ARCH_QCOM|^CONFIG_SCSI_UFS_QCOM|^CONFIG_EROFS_FS=|^CONFIG_F2FS_FS=' "$O/.config" | head -8

echo
echo "=== 开始编译（Image + modules）==="
cd "$C" || exit 1
make O=$O ARCH=arm64 LLVM=1 -j4 Image modules > /root/kp16_build.log 2>&1
echo "EXIT=$?"
echo "  错误数: $(grep -ciE 'error:' /root/kp16_build.log)"
grep -iE 'error:' /root/kp16_build.log | head -8
echo "  Image: $(ls -l $O/arch/arm64/boot/Image 2>/dev/null | awk '{print $5}')"
echo "  .ko:   $(find $O -name '*.ko' 2>/dev/null | wc -l)"
echo "  release: $(cat $O/include/config/kernel.release 2>/dev/null)"
