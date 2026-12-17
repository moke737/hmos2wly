# Scripts from the 2026-12-14 session

Building the official OnePlus 10 Pro kernel (Linux 5.10.236) with the OpenHarmony
access-token / binder patches.  See `docs/FINDINGS.md` appendix BT for the full story.

Source repositories (both branch `oneplus/sm8450_b_16.0_oneplus_10_pro`):

* `https://github.com/OnePlusOSS/android_kernel_common_oneplus_sm8450` (GKI tree, 1.3 GB)
* `https://github.com/OnePlusOSS/android_kernel_modules_and_devicetree_oneplus_sm8450`
  (build/oplus/qcom + vendor, 382 MB)

| script | what it does |
|---|---|
| `assemble_platform.sh` | builds `/root/kp16/kernel_platform/{common,build,oplus,qcom}` + `vendor` from the two OSS repos. |
| `find_oplus_kconfig.sh`, `build_common_config.sh` | the public tree sources `kernel/oplus_cpu/sched/Kconfig`, which is not published; remove that hook and apply the device's own extracted config (`/root/m0b/stock_kernel_config.txt`). |
| `patch_op16_tree.sh`, `patch_binder_op16.py` | apply Janlay's access-token patch and the hmos2sweet async sender-pid patch, plus the manual `binder_internal.h` / `binder.c` hunks (5.10 keeps the structs in `binder_internal.h`). |
| `config_op16_final.sh` | add `ACCESS_TOKENID`, `BINDER_SENDER_INFO`, `PID_NS`, `USER_NS`, `PSTORE_RAM`, `DEVTMPFS`, the binder devices, and pin the release string. |
| `fix_clang18_build.sh`, `fix_kgdb_and_clean.sh` | the clang 18 fixes: `stack_pointer.h` statement expression, `kgdb.h` `"i"` constraint, and cleaning the tree so the release string has no `+`. |
| `build_op16.sh` | `make O=/root/kp16/out ARCH=arm64 LLVM=1 CROSS_COMPILE=aarch64-linux-gnu- -j4 Image`. |
| `pack_op16_boot.sh` | pack the 44 MB `Image` with the test105 ramdisk and **no AVB tail** (appendix BS.1) into `E:\1+10pro\_tmp\oh_op16.img`. |

Critical details:

* **Always pass `CROSS_COMPILE=aarch64-linux-gnu-` with `LLVM=1`** - without it the arm64
  vdso compiles for the host and fails with "unknown register name 'x1' in asm".
* **Pin the release string**: `EXTRAVERSION = -o-g5012cb8f472f` in the top-level Makefile
  and a `scripts/setlocalversion` stub that prints nothing, tree committed.  The result
  `5.10.236-o-g5012cb8f472f` is byte-identical to the stock kernel, so the stock
  vendor_boot modules load without rebuilding them.
* Do **not** rebuild vendor_boot; the stock one is compatible once the release string
  matches.

Expected result:

```
Image   44,247,552 bytes   Linux version 5.10.236-o-g5012cb8f472f (root@moke)
        CONFIG_ACCESS_TOKENID=y  CONFIG_BINDER_SENDER_INFO=y
        CONFIG_PID_NS=y  CONFIG_USER_NS=y  CONFIG_MODVERSIONS=y
boot    44,634,112 bytes   (kernel + test105 ramdisk, no tail)
```
