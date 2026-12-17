#!/bin/bash
# Final config: exactly the stock one plus the four things OpenHarmony needs, and
# the kernel release string pinned to the stock one so the stock vendor_boot
# modules load without rebuilding them.
set -uo pipefail
C=/root/kp16/kernel_platform/common
O=/root/kp16/out

cd "$C" || exit 1

echo "=== 1. 修改配置 ==="
./scripts/config --file "$O/.config" \
	-e ACCESS_TOKENID \
	-e BINDER_SENDER_INFO \
	-e PID_NS \
	-e USER_NS \
	-e PSTORE_RAM \
	-e DEVTMPFS \
	-e DEVTMPFS_MOUNT \
	--set-str ANDROID_BINDER_DEVICES "binder,hwbinder,vndbinder" 2>&1 | head -5

echo "=== 2. 版本号对齐原厂（vermagic 一致）==="
./scripts/config --file "$O/.config" \
	--set-str LOCALVERSION "-o-g5012cb8f472f" \
	-d LOCALVERSION_AUTO 2>&1 | head -5

echo
echo "=== 3. olddefconfig ==="
timeout 900 make O=$O ARCH=arm64 LLVM=1 olddefconfig 2>&1 | tail -4

echo
echo "=== 4. 确认 ==="
grep -E '^CONFIG_ACCESS_TOKENID|^CONFIG_BINDER_SENDER_INFO|^CONFIG_PID_NS|^CONFIG_USER_NS|^CONFIG_LOCALVERSION|^CONFIG_LOCALVERSION_AUTO|^CONFIG_DEVTMPFS=|^CONFIG_MODVERSIONS|^CONFIG_ANDROID_BINDER_DEVICES' "$O/.config"

echo
echo "=== 5. 内核 release 字符串 ==="
cat "$O/include/config/kernel.release" 2>/dev/null || echo "(还没生成)"
