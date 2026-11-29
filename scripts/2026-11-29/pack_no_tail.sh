#!/bin/bash
# The old session's boot images were ~50 MB with NO AVB tail.  Our images carried
# the 182 MB tail and may have been rejected by the bootloader (which would then
# silently fall back to the other slot - which looks like "the kernel ran").
# Build a no-tail image: stock kernel (gzip) + test105 ramdisk.
set -uo pipefail
V=/root/m0b/ohos_boot
W="/mnt/e/1+10pro/1+10pro[HMOS]"
STOCK="/mnt/e/1+10pro/_fishan155/images/boot.img"

echo "=== 打包无 tail 镜像 ==="
rm -rf "$V/hdr_nt" && mkdir -p "$V/hdr_nt"
python3 "$W/tools/bootimg4.py" unpack "$STOCK" "$V/hdr_nt" >/dev/null 2>&1
rm -f "$V/hdr_nt/tail.bin"
echo "  kernel: $(stat -c%s "$V/hdr_nt/kernel")"
echo "  hdr 内容: $(ls "$V/hdr_nt")"

python3 "$W/tools/bootimg4.py" pack "$V/hdr_nt" "$V/out_nt.img" \
	--ramdisk "$V/t105_rd.lz4" --cmdline "" 2>&1 | tail -2
T=$(stat -c%s "$V/out_nt.img" 2>/dev/null || echo 0)
echo "  total: $T"
cp -f "$V/out_nt.img" /mnt/e/1+10pro/_tmp/oh_notail.img
echo NOTAIL_READY
