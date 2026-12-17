#!/bin/bash
# Package the official OnePlus kernel (with the OpenHarmony patches) together
# with the proven test105 ramdisk and NO AVB tail (appendix BS.1).
set -uo pipefail
V=/root/m0b/ohos_boot
W="/mnt/e/1+10pro/1+10pro[HMOS]"
STOCK="/mnt/e/1+10pro/_fishan155/images/boot.img"
K=/root/kp16/out/arch/arm64/boot/Image

echo "=== 1. 内核信息 ==="
ls -l "$K"
strings "$K" 2>/dev/null | grep -m1 'Linux version' | cut -c1-100

echo
echo "=== 2. 打包（44 MB 内核 + test105 ramdisk，无 tail）==="
rm -rf "$V/hdr_op16" && mkdir -p "$V/hdr_op16"
python3 "$W/tools/bootimg4.py" unpack "$STOCK" "$V/hdr_op16" >/dev/null 2>&1
rm -f "$V/hdr_op16/tail.bin"
cp -f "$K" "$V/hdr_op16/kernel"
python3 "$W/tools/bootimg4.py" pack "$V/hdr_op16" "$V/out_op16.img" \
	--ramdisk "$V/t105_rd.lz4" --cmdline "" 2>&1 | tail -1
T=$(stat -c%s "$V/out_op16.img" 2>/dev/null || echo 0)
echo "  total: $T / 201326592"
cp -f "$V/out_op16.img" /mnt/e/1+10pro/_tmp/oh_op16.img
ls -l /mnt/e/1+10pro/_tmp/oh_op16.img
echo OP16_READY
