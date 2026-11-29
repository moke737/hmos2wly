#!/bin/bash
set -uo pipefail
V=/root/m0b/ohos_boot
W="/mnt/e/1+10pro/1+10pro[HMOS]"

echo "=== 1. 旧会话的 preinit 编译脚本 ==="
cat "$W/m0b/build_preinit_ohos.sh" 2>/dev/null | head -40

echo
echo "=== 2. 编译 preinit_test105 ==="
aarch64-linux-gnu-gcc -O2 -static -s -o "$V/preinit_test105" "$V/preinit_test105.c" 2>&1 | head -20
ls -l "$V/preinit_test105" 2>/dev/null && echo "  编译成功 ✓" || echo "  编译失败 ✗"

echo
echo "=== 3. super_raw.img 信息 ==="
ls -l /root/super/super_raw.img
echo "  super 分区大小: 11274289152"
echo "  super_raw 大小: $(stat -c%s /root/super/super_raw.img)"
