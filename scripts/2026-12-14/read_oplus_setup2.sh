#!/bin/bash
set -uo pipefail
KP=/root/op16-mods/kernel_platform

echo "=== oplus_setup.sh（60-160 行）==="
sed -n '60,160p' "$KP/oplus/build/oplus_setup.sh" 2>/dev/null

echo
echo "=== common 树里的 oplus 目录 ==="
ls /root/op16-kernel/kernel/oplus_cpu 2>/dev/null | head -10
ls /root/op16-kernel/kernel/oplus_cpu/sched 2>/dev/null | head -5
echo "  --- 是否有 Kconfig ---"
ls -l /root/op16-kernel/kernel/oplus_cpu/sched/Kconfig 2>/dev/null || echo "(缺失)"

echo
echo "=== oplus 仓库里的 oplus_cpu ==="
find "$KP/oplus" -maxdepth 3 -name 'oplus_cpu' -o -maxdepth 3 -name 'sched' -type d 2>/dev/null | head -5
