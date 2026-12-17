#!/bin/bash
# Apply the OpenHarmony access-token + binder-sender-info patches to the official
# OnePlus tree, and set the kernel release string to the stock one so the stock
# vendor_boot modules keep working.
set -uo pipefail
C=/root/kp16/kernel_platform/common
J=/root/sm986n/patches/harmonyos6
H=/root/hmos2sweet/src/kernel/patches

echo "=== 1. 应用 Janlay access_token 补丁 ==="
cd "$C" || exit 1
patch -p1 --forward --no-backup-if-mismatch --reject-file=/tmp/rej_op16_1.rej \
	< "$J/0001-access-token-binder-reference.patch" > /tmp/p_op16_1.log 2>&1
echo "  rc=$?"
grep -E 'Hunk|FAILED|Skipping' /tmp/p_op16_1.log | head -15
ls -l /tmp/rej_op16_1.rej 2>/dev/null && echo "  (有 reject，需手工)" || echo "  ✓ 无 reject"

echo
echo "=== 2. 新文件是否创建 ==="
ls -l "$C/drivers/accesstokenid/" 2>/dev/null

echo
echo "=== 3. 应用 binder 异步 pid 补丁 ==="
patch -p1 --forward --no-backup-if-mismatch --reject-file=/tmp/rej_op16_9.rej \
	< "$H/0009-binder-report-the-sender-pid-of-one-way-transactions.patch" > /tmp/p_op16_9.log 2>&1
echo "  rc=$?"
grep -E 'Hunk|FAILED' /tmp/p_op16_9.log | head -8

echo
echo "=== 4. 关键文件状态 ==="
grep -n 'CONFIG_ACCESS_TOKENID' "$C/drivers/android/binder.c" 2>/dev/null | head -3
grep -n 'struct access_token tokens;' "$C/drivers/android/binder_internal.h" 2>/dev/null | head -2 || echo "  binder_internal.h 未打补丁（5.10 结构体位置）"
grep -n 'token;' "$C/include/linux/sched.h" 2>/dev/null | head -2
