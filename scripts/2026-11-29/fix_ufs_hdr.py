#!/usr/bin/env python3
"""Fix the void inline stub in ufs-qcom.h that fails with -Werror=-Wreturn-type."""
import io

p = "/root/sm8450-kernel/drivers/scsi/ufs/ufs-qcom.h"
with io.open(p, encoding="utf-8", errors="surrogateescape") as f:
    s = f.read()

old = """static inline void ufs_qcom_ice_disable(struct ufs_qcom_host *host)
{
	return 0;
}"""

new = """static inline void ufs_qcom_ice_disable(struct ufs_qcom_host *host)
{
}"""

if old in s:
    s = s.replace(old, new, 1)
    with io.open(p, "w", encoding="utf-8", errors="surrogateescape") as f:
        f.write(s)
    print("patched ufs-qcom.h")
else:
    print("pattern not found")
