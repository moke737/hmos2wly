#!/bin/bash
set -uo pipefail
KP=/root/op16-mods/kernel_platform

echo "=== oplus/config 目录 ==="
ls "$KP/oplus/config" | head -20

echo
echo "=== build.config.msm.wapio.oplus ==="
cat "$KP/oplus/config/build.config.msm.wapio.oplus" 2>/dev/null | head -40

echo
echo "=== oplus/build ==="
ls "$KP/oplus/build" | head -20

echo
echo "=== build/build.config ==="
head -25 "$KP/build/build.config" 2>/dev/null

echo
echo "=== gki 目录（build/gki）==="
ls "$KP/build/gki" 2>/dev/null | head -10

echo
echo "=== common 树里的 oplus 钩子 ==="
grep -rn 'kernel/oplus' /root/op16-kernel/init/Kconfig 2>/dev/null | head -5
ls /root/op16-kernel/kernel/ 2>/dev/null | grep -i oplus | head -5
