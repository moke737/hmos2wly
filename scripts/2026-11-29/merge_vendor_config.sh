#!/bin/bash
# Merge the kernel tree's own vendor config fragments (SoC + OPLUS drivers) into
# our .config, then re-apply the options OpenHarmony needs, and rebuild.
set -uo pipefail
K=/root/sm8450-kernel
O=/root/sm8450-out
cd "$K" || exit 1

echo "=== 1. 合并 vendor 配置片段 ==="
for f in vendor/waipio_GKI.config vendor/oplus/waipio_GKI.config vendor/waipio_consolidate.config; do
	if [ -f "arch/arm64/configs/$f" ]; then
		timeout 300 make O=$O ARCH=arm64 "$f" 2>&1 | tail -2
		echo "  merged $f"
	else
		echo "  MISSING $f"
	fi
done

echo
echo "=== 2. 重新启用鸿蒙需要的选项 ==="
./scripts/config --file "$O/.config" \
	-e ARCH_WAIPIO -e PID_NS -e USER_NS -e DEVTMPFS -e DEVTMPFS_MOUNT \
	-e ACCESS_TOKENID -e BINDER_SENDER_INFO \
	-e SCSI_UFS_QCOM -e SCSI_UFS_QCOM_ICE \
	-e EROFS_FS -e F2FS_FS -e BLK_DEV_LOOP \
	-e PSTORE -e PSTORE_RAM -e PSTORE_CONSOLE \
	-e ANDROID_BINDER_IPC -e ANDROID_BINDERFS 2>&1 | head -3
./scripts/config --file "$O/.config" --set-str ANDROID_BINDER_DEVICES "binder,hwbinder,vndbinder"

echo
echo "=== 3. olddefconfig ==="
timeout 600 make O=$O ARCH=arm64 LLVM=1 olddefconfig 2>&1 | tail -3

echo
echo "=== 4. 关键配置确认 ==="
grep -E '^CONFIG_ARCH_WAIPIO|^CONFIG_PID_NS|^CONFIG_USER_NS|^CONFIG_DEVTMPFS=|^CONFIG_ACCESS_TOKENID|^CONFIG_BINDER_SENDER_INFO|^CONFIG_SCSI_UFS_QCOM=|^CONFIG_F2FS_FS=|^CONFIG_EROFS_FS=|^CONFIG_BLK_DEV_LOOP=|^CONFIG_PSTORE_RAM=|^CONFIG_ANDROID_BINDER_DEVICES' "$O/.config"
