#!/usr/bin/env python3
"""Pack vendor_boot (fixed): the ramdisk must start at page_size (4096), not at
the end of the 2128-byte header."""
import io
import os
import struct
import subprocess
import sys

STOCK = "/mnt/e/1+10pro/_fishan155/images/vendor_boot.img"
OUT_IMG = "/root/m0b/ohos_boot/vendor_boot_ours.img"
OUT_E = "/mnt/e/1+10pro/_tmp/vendor_boot_ours.img"
WORK = "/root/vbpack"

PAGE_CONF = 4096


def align(x, a):
    return (x + a - 1) // a * a


def sh(cmd):
    return subprocess.run(cmd, shell=True, check=True, capture_output=True, text=True)


d = open(STOCK, "rb").read()
assert d[:8] == b"VNDRBOOT"
(hdr_ver, page_size, kernel_addr, ramdisk_addr, vend_size) = struct.unpack_from("<5I", d, 8)
cmdline = d[28:28 + 2048]
tags_addr, = struct.unpack_from("<I", d, 2076)
name = d[2080:2096]
header_size, dtb_size = struct.unpack_from("<2I", d, 2096)
dtb_addr, = struct.unpack_from("<Q", d, 2104)
print("stock: page=%d hdr=%d rd=%d dtb=%d" % (page_size, header_size, vend_size, dtb_size))

off = page_size
dtb_off = off + align(vend_size, page_size)
dtb = d[dtb_off:dtb_off + dtb_size]

new_lz4 = os.path.join(WORK, "new_rd.lz4")
new_rd = open(new_lz4, "rb").read()
print("new vendor ramdisk:", len(new_rd))

out = bytearray()
out += b"VNDRBOOT"
out += struct.pack("<5I", hdr_ver, page_size, kernel_addr, ramdisk_addr, len(new_rd))
out += cmdline
out += struct.pack("<I", tags_addr)
out += name
out += struct.pack("<2I", header_size, dtb_size)
out += struct.pack("<Q", dtb_addr)
# pad to the page size - this is what the bootloader expects
out += b"\x00" * (page_size - len(out))
assert len(out) == page_size
out += new_rd
out += b"\x00" * (align(len(new_rd), page_size) - len(new_rd))
out += dtb
out += b"\x00" * (align(len(dtb), page_size) - len(dtb))
while len(out) % (1024 * 1024):
    out += b"\x00"

open(OUT_IMG, "wb").write(bytes(out))
sh("cp -f %s %s" % (OUT_IMG, OUT_E))
print("wrote", len(out), "bytes")

# self check: parse it back
v = open(OUT_IMG, "rb").read()
(hv, ps, ka, ra, vs) = struct.unpack_from("<5I", v, 8)
print("verify: hdr_ver=%d page=%d ramdisk_size=%d (expect %d)" % (hv, ps, vs, len(new_rd)))
print("verify: ramdisk at %d starts with %s" % (ps, v[ps:ps + 4].hex()))
print("VB2_READY")
