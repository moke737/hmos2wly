#!/bin/bash
# More clang-18 fallout: the arm64 kgdb breakpoint immediate does not fit the "I"
# constraint.  Use "i" and clean untracked files so the release string has no "+".
set -uo pipefail
C=/root/kp16/kernel_platform/common

echo "=== 1. 修 asm/kgdb.h 立即数约束 ==="
python3 - <<'PY'
import io
p = "/root/kp16/kernel_platform/common/arch/arm64/include/asm/kgdb.h"
s = io.open(p, encoding="utf-8", errors="surrogateescape").read()
old = 'asm ("brk %0" : : "I" (KGDB_COMPILED_DBG_BRK_IMM));'
new = 'asm ("brk %0" : : "i" (KGDB_COMPILED_DBG_BRK_IMM));'
if old in s:
    s = s.replace(old, new, 1)
    io.open(p, "w", encoding="utf-8", errors="surrogateescape").write(s)
    print("  patched kgdb.h")
else:
    print("  pattern not found")
PY

echo
echo "=== 2. 清理未跟踪文件（消掉 vermagic 的 +）==="
cd "$C" || exit 1
git clean -fdx -e '*.orig' 2>/dev/null | head -5 || true
rm -f init/Kconfig.orig 2>/dev/null
git status --porcelain 2>/dev/null | head -5
echo "  (空 = 干净)"

echo
echo "=== 3. 重新生成 release ==="
rm -f /root/kp16/out/include/config/kernel.release
make O=/root/kp16/out ARCH=arm64 LLVM=1 prepare 2>&1 | tail -4
echo "  release: $(cat /root/kp16/out/include/config/kernel.release 2>/dev/null)"
