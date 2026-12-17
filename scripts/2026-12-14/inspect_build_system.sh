#!/bin/bash
set -uo pipefail
KP=/root/op16-mods/kernel_platform

echo "=== build 目录 ==="
ls "$KP/build" | head -25

echo
echo "=== 顶层构建入口 ==="
ls "$KP"/build*.sh "$KP"/*.sh 2>/dev/null | head -10
find "$KP" -maxdepth 2 -name 'build.sh' -o -maxdepth 2 -name '*build*.sh' 2>/dev/null | head -10

echo
echo "=== build.config 文件 ==="
find "$KP" -maxdepth 3 -name 'build.config*' 2>/dev/null | head -15

echo
echo "=== oplus / qcom 顶层 ==="
ls "$KP/oplus" 2>/dev/null | head -10
echo "--- qcom ---"
ls "$KP/qcom" 2>/dev/null | head -10

echo
echo "=== README / 说明 ==="
ls "$KP"/*.md "$KP"/README* 2>/dev/null | head -5
head -30 "$KP/README.md" 2>/dev/null
