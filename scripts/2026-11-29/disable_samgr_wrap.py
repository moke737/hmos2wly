#!/usr/bin/env python3
"""Disable test105's samgr/hdf_devmgr wrapping so the real service binaries run."""
import io

p = "/root/m0b/ohos_boot/preinit_test105.c"
with io.open(p, encoding="utf-8", errors="surrogateescape") as f:
    s = f.read()

old = """	wrap_service("samgr");
	wrap_service("hdf_devmgr");"""

new = """	/* The wrappers copy the service into the HarmonyOS data image and bind a
	 * script over it.  The data image gets replaced later in boot, so the
	 * script cannot exec the copy and the services never start.  Run the real
	 * binaries directly instead. */
	(void)0; /* wrap_service("samgr"); wrap_service("hdf_devmgr"); */"""

if old in s:
    s = s.replace(old, new, 1)
    with io.open(p, "w", encoding="utf-8", errors="surrogateescape") as f:
        f.write(s)
    print("patched: samgr wrap disabled")
else:
    print("pattern not found")
