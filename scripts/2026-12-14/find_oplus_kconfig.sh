#!/bin/bash
# The public OSS tree sources oplus-only Kconfig files that are not published
# (kernel/oplus_cpu/*, kernel/oplus_*), which is why the stock config cannot be
# used as-is.  Strip those source lines so the tree builds the QCOM/GKI part with
# the device's own extracted config.
set -uo pipefail
C=/root/kp16/kernel_platform/common

echo "=== 1. 找所有 oplus Kconfig 钩子 ==="
grep -rn 'source "kernel/oplus\|source "drivers/oplus\|source "techpack/oplus' "$C" --include='Kconfig' --include='Kconfig.*' 2>/dev/null | head -40

echo
echo "=== 2. 统计 ==="
grep -rln 'source "kernel/oplus\|source "drivers/oplus\|source "techpack/oplus' "$C" --include='Kconfig' --include='Kconfig.*' 2>/dev/null | wc -l | xargs echo "  涉及文件数:"
