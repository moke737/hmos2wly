#!/bin/bash
set -uo pipefail
C=/root/kp16/kernel_platform/common

echo "=== binder_internal.h: binder_thread 尾部 ==="
grep -n 'struct binder_thread {' -A 22 "$C/drivers/android/binder_internal.h" | tail -12

echo
echo "=== binder_internal.h: binder_transaction 尾部 ==="
grep -n 'struct binder_transaction {' -A 32 "$C/drivers/android/binder_internal.h" | tail -12

echo
echo "=== binder.c: thread_read 的 sender_pid 段落 ==="
grep -n 'trd->sender_pid' "$C/drivers/android/binder.c" | head -3
sed -n '4990,5015p' "$C/drivers/android/binder.c"
