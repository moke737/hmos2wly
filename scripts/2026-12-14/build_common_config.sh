#!/bin/bash
# Strip the unpublished oplus Kconfig hook and build the device config.
set -uo pipefail
C=/root/kp16/kernel_platform/common
O=/root/kp16/out

echo "=== 1. 移除 oplus Kconfig 钩子 ==="
cp -n "$C/init/Kconfig" "$C/init/Kconfig.orig" 2>/dev/null || true
python3 - <<'PY'
import io
p = "/root/kp16/kernel_platform/common/init/Kconfig"
s = io.open(p, encoding="utf-8", errors="surrogateescape").read()
old = 'source "kernel/oplus_cpu/sched/Kconfig"'
if old in s:
    s = s.replace(old, '# ' + old + '   (removed: oplus sources are not published)')
    io.open(p, "w", encoding="utf-8", errors="surrogateescape").write(s)
    print("  removed hook")
else:
    print("  hook not found")
PY

echo
echo "=== 2. 用原厂配置 olddefconfig ==="
rm -rf "$O" && mkdir -p "$O"
cp -f /root/m0b/stock_kernel_config.txt "$O/.config"
cd "$C" || exit 1
timeout 900 make O=$O ARCH=arm64 LLVM=1 olddefconfig 2>&1 | tail -8

echo
echo "=== 3. 结果检查 ==="
if [ -f "$O/.config" ]; then
	echo "  配置项: $(grep -cE '^CONFIG_' "$O/.config")"
	grep -E '^CONFIG_ARCH_WAIPIO|^CONFIG_SCSI_UFS_QCOM|^CONFIG_DEVTMPFS=|^CONFIG_F2FS_FS=|^CONFIG_EROFS_FS=|^CONFIG_MODVERSIONS|^CONFIG_LOCALVERSION' "$O/.config" | head -10
else
	echo "  ✗ 没有生成配置"
fi
