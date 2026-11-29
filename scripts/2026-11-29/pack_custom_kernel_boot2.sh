#!/bin/bash
# Package our custom kernel (gzip compressed like the stock one) + the preinit
# ramdisk into a boot.img with the AVB tail kept.
set -uo pipefail
V=/root/m0b/ohos_boot
W="/mnt/e/1+10pro/1+10pro[HMOS]"
K=/root/sm8450-out/arch/arm64/boot/Image
STOCK="/mnt/e/1+10pro/_fishan155/images/boot.img"

echo "=== 1. 压缩内核 ==="
if [ ! -f "$K" ]; then echo "  !!! Image 缺失"; exit 1; fi
gzip -9 -n -c "$K" > "$V/Image.gz"
echo "  Image    : $(stat -c%s "$K")"
echo "  Image.gz : $(stat -c%s "$V/Image.gz")"
head -c 4 "$V/Image.gz" | od -An -tx1

echo
echo "=== 2. ramdisk（原厂基础 + preinit）==="
RD=$V/ohk_rd
rm -rf "$RD"
cp -a "$V/stock_boot_rd/root" "$RD"
rm -f "$RD/init.real" "$RD/kernelsu.ko" "$RD/init"
cp -f "$V/preinit_negroni" "$RD/init"
chmod 755 "$RD/init"
mkdir -p "$RD/proc" "$RD/sys" "$RD/dev" "$RD/etc" "$RD/hostdata" "$RD/h6cache" "$RD/tmp"
( cd "$RD" && find . -print0 | cpio --null -o -H newc --owner 0:0 2>/dev/null > "$V/ohk_rd.cpio" )
lz4 -l -12 -B4M -f "$V/ohk_rd.cpio" "$V/ohk_rd.lz4" >/dev/null 2>&1
echo "  ramdisk lz4: $(stat -c%s "$V/ohk_rd.lz4")"

echo
echo "=== 3. 打包 ==="
rm -rf "$V/hdr_ohk" && mkdir -p "$V/hdr_ohk"
python3 "$W/tools/bootimg4.py" unpack "$STOCK" "$V/hdr_ohk" >/dev/null 2>&1
cp -f "$V/Image.gz" "$V/hdr_ohk/kernel"
python3 "$W/tools/bootimg4.py" pack "$V/hdr_ohk" "$V/out_ohk.img" \
	--ramdisk "$V/ohk_rd.lz4" --cmdline "" --keep-tail | tail -2
T=$(stat -c%s "$V/out_ohk.img" 2>/dev/null || echo 0)
echo "  total: $T / 201326592"
if [ "$T" -gt 0 ] && [ "$T" -le 201326592 ]; then
	cp -f "$V/out_ohk.img" /mnt/e/1+10pro/_tmp/ohk_full.img
	echo OHK_READY
else
	echo OHK_FAILED
fi
