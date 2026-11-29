#!/bin/bash
# Repack test105 (samgr wrap disabled) with the stock kernel, no AVB tail.
set -uo pipefail
V=/root/m0b/ohos_boot
W="/mnt/e/1+10pro/1+10pro[HMOS]"
STOCK="/mnt/e/1+10pro/_fishan155/images/boot.img"

echo "=== 1. ramdisk ==="
RD=$V/t105b_rd
rm -rf "$RD"
cp -a "$V/stock_boot_rd/root" "$RD"
rm -f "$RD/init" "$RD/init.real" "$RD/kernelsu.ko"
cp -f /tmp/p105b "$RD/init"
chmod 755 "$RD/init"
mkdir -p "$RD/proc" "$RD/sys" "$RD/dev" "$RD/etc" "$RD/mnt" "$RD/tmp" "$RD/usr" "$RD/system" "$RD/data"
( cd "$RD" && find . -print0 | cpio --null -o -H newc --owner 0:0 2>/dev/null > "$V/t105b.cpio" )
lz4 -l -12 -B4M -f "$V/t105b.cpio" "$V/t105b.lz4" >/dev/null 2>&1
echo "  lz4: $(stat -c%s "$V/t105b.lz4")"

echo "=== 2. pack ==="
rm -rf "$V/hdr_t105b" && mkdir -p "$V/hdr_t105b"
python3 "$W/tools/bootimg4.py" unpack "$STOCK" "$V/hdr_t105b" >/dev/null 2>&1
rm -f "$V/hdr_t105b/tail.bin"
python3 "$W/tools/bootimg4.py" pack "$V/hdr_t105b" "$V/out_t105b.img" \
	--ramdisk "$V/t105b.lz4" --cmdline "" 2>&1 | tail -1
cp -f "$V/out_t105b.img" /mnt/e/1+10pro/_tmp/oh_t105b.img
ls -l /mnt/e/1+10pro/_tmp/oh_t105b.img
echo T105B_READY
