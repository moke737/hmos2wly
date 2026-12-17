#!/bin/bash
# clang 18 rejects the classic `register ... asm("sp")` declaration and the kgdb
# constraint.  Patch the header with a statement expression and disable KGDB.
set -uo pipefail
C=/root/kp16/kernel_platform/common

echo "=== 1. stack_pointer.h（clang 18 兼容）==="
cat > "$C/arch/arm64/include/asm/stack_pointer.h" <<'EOF'
/* SPDX-License-Identifier: GPL-2.0 */
#ifndef __ASM_STACK_POINTER_H
#define __ASM_STACK_POINTER_H

/*
 * how to get the current stack pointer from C
 *
 * clang 18 refuses the classic `register unsigned long x asm("sp")` declaration
 * ("register 'sp' unsuitable for global register variables"), so use a statement
 * expression there instead.  GCC keeps the original form.
 */
#if defined(__clang__) && __clang_major__ >= 18
#define current_stack_pointer ({			\
	unsigned long __sp;				\
	asm volatile("mov %0, sp" : "=r" (__sp));	\
	__sp;						\
})
#else
register unsigned long current_stack_pointer asm ("sp");
#endif

#endif /* __ASM_STACK_POINTER_H */
EOF
cat "$C/arch/arm64/include/asm/stack_pointer.h"

echo
echo "=== 2. 关闭 KGDB ==="
cd "$C" || exit 1
./scripts/config --file /root/kp16/out/.config -d KGDB -d KGDB_SERIAL_CONSOLE -d DEBUG_INFO 2>&1 | head -3
make O=/root/kp16/out ARCH=arm64 LLVM=1 olddefconfig 2>&1 | tail -2

echo
echo "=== 3. 提交改动并重建 release ==="
git add -A && git -c user.name=build -c user.email=b@b commit -m "arm64: stack pointer access for clang 18" 2>&1 | head -2
rm -f /root/kp16/out/include/config/kernel.release
make O=/root/kp16/out ARCH=arm64 LLVM=1 prepare 2>&1 | tail -3
echo "  release: $(cat /root/kp16/out/include/config/kernel.release 2>/dev/null)"
