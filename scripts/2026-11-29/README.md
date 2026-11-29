# Scripts from the 2026-11-29 session

These are the helpers that actually got used while reproducing the HarmonyOS boot and
pushing the custom kernel.  They are kept here because the same operations will be needed
again; see `docs/FINDINGS.md` appendix BS for the full story.

| script | what it does |
|---|---|
| `pack_no_tail.sh` | packs a boot image **without** the 182 MiB AVB tail.  Images that keep the tail are rejected by the bootloader, which then silently boots the other slot - that trap cost months (BS.1). |
| `pack_vendor_boot2.py` | packs a `vendor_boot` (VNDRBOOT v4) that carries our kernel modules.  The vendor ramdisk **must** start at `page_size` (4096), not at the end of the 2128-byte header (BS.6). |
| `scan_logdump.sh`, `read_kernel_logdump.sh`, `check_pstore2.sh` | read the observation channels: logdump offset 0 (preinit rlog) and offset 4 MiB (bootloader-captured kernel log).  pstore is empty on this device (BS.2). |
| `parse_lp_meta2.py` | parses the stock liblp metadata (`super_meta.10010111.raw`) into partition names, extents and raw offsets inside `super`. |
| `patch_binder_manual.py` | applies the access-token / binder-sender-info hunks that Janlay's patch 0001 cannot place automatically because 5.10 moved `struct binder_thread` and `struct binder_transaction` into `binder_internal.h`. |
| `disable_samgr_wrap.py` | comments out the two `wrap_service()` calls in `preinit_test105.c` so the real samgr runs instead of the LD_PRELOAD wrapper (BS.4). |
| `merge_vendor_config.sh`, `find_ufs_deps.sh`, `fix_ufs_hdr.py` | correct kernel configuration work: merge the tree's `vendor/waipio_GKI.config` fragments (without them `CONFIG_ARCH_WAIPIO` is unset and the kernel cannot bring the board up), and work around the UFS/thermal build errors (BS.7). |
| `pack_custom_kernel_boot2.sh`, `pack_t105b.sh`, `compile_test105.sh` | build the test images: our kernel + test105 ramdisk, and the stock kernel + test105 ramdisk, both without the tail. |
| `boot_chain.c`, `tiny_bc.c` | minimal `/init` probes.  They also document two aarch64 traps: `O_DIRECTORY` is `0040000` (the x86 `0200000` makes `open()` fail with `EINVAL`), and a static binary replacing `/init` that segfaults looks exactly like "the kernel never ran our init". |

Conventions used by most of them:

```
W="/mnt/e/1+10pro/1+10pro[HMOS]"      windows side
STOCK=/mnt/e/1+10pro/_fishan155/images/boot.img
python3 "$W/tools/bootimg4.py" unpack/pack ...
phone: adb E:\1+10pro\_flashtool\adb.exe, fastboot ...\fastboot.exe, serial 2f05d2cc
```
