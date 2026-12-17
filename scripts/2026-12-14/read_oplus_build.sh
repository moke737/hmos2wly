#!/bin/bash
set -uo pipefail
KP=/root/op16-mods/kernel_platform

echo "=== oplus_setup.sh ==="
head -60 "$KP/oplus/build/oplus_setup.sh" 2>/dev/null

echo
echo "=== oplus_build_kernel.sh ==="
head -80 "$KP/oplus/build/oplus_build_kernel.sh" 2>/dev/null
