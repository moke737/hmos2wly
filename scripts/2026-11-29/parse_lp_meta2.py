#!/usr/bin/env python3
"""Parse the stock LP metadata with the correct liblp header layout."""
import struct
import sys

p = "/mnt/e/1+10pro/NE2210domestic_11_16.0.3.520CN01_2026031822560133/IMAGES/super_meta.10010111.raw"
d = open(p, "rb").read()
print("file size:", len(d))

mi = d.find(b"0PLA")
print("metadata magic at:", mi)
if mi < 0:
    sys.exit("no metadata")

off = mi
magic, = struct.unpack_from("<I", d, off)
major, minor = struct.unpack_from("<HH", d, off + 4)
header_size, header_checksum, tables_size, tables_checksum = struct.unpack_from("<IIII", d, off + 8)
descs = struct.unpack_from("<12I", d, off + 24)   # 4 table descriptors
flags, = struct.unpack_from("<I", d, off + 24 + 48)
print("magic=0x%08x version=%d.%d header_size=%d tables_size=%d flags=%u" %
      (magic, major, minor, header_size, tables_size, flags))

def desc(i):
    return descs[i * 3], descs[i * 3 + 1], descs[i * 3 + 2]

tables = d[off + header_size: off + header_size + tables_size]
print("tables bytes:", len(tables))

def read_table(idx, fmt_size):
    t_off, t_num, t_esize = desc(idx)
    rows = []
    for i in range(t_num):
        base = t_off + i * t_esize
        rows.append(tables[base:base + fmt_size])
    return rows, t_esize

# partitions
prows, pes = read_table(0, 60)
print("\npartitions: %d (entry_size=%d)" % (len(prows), pes))
parts = []
print("%-16s %8s %8s %12s %12s" % ("name", "first_ex", "n_ext", "num_sectors", "size MiB"))
for r in prows:
    name = r[:36].split(b"\x00")[0].decode(errors="replace")
    attrs, fe, ne, gid = struct.unpack_from("<IIII", r, 36)
    nsect, = struct.unpack_from("<Q", r, 52)
    parts.append((name, fe, ne, nsect, gid))
    print("%-16s %8d %8d %12d %12.1f" % (name, fe, ne, nsect, nsect * 512 / 2**20))

# extents
erows, ees = read_table(1, 24)
print("\nextents: %d (entry_size=%d)" % (len(erows), ees))
exts = []
for r in erows:
    ns, tt, td, ts = struct.unpack_from("<QIQI", r)
    exts.append((ns, td))
    print("  ext: sectors=%-10d target_data=%-12d offset=%d" % (ns, td, td * 512))

# groups
grows, ges = read_table(2, 40)
print("\ngroups: %d" % len(grows))
for r in grows:
    name = r[:36].split(b"\x00")[0].decode(errors="replace")
    flags_, = struct.unpack_from("<I", r, 36)
    print("  %-16s flags=%u" % (name, flags_))

print("\n=== partition -> super offset ===")
for name, fe, ne, nsect, gid in parts:
    if ne:
        ns, td = exts[fe]
        print("%-16s offset=%-12d size=%-12d" % (name, td * 512, ns * 512))
