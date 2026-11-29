#!/bin/sh
# The bootloader captures the kernel log into logdump at +4 MiB.  Search it for
# our messages and for the storage bring-up.
LOG=/dev/block/by-name/logdump

echo "=== 1. 我们的 preinit 消息（hmos-negroni）==="
dd if=$LOG bs=1M skip=4 count=12 2>/dev/null | strings | grep -a 'hmos-negroni' | head -30

echo
echo "=== 2. HSTAGE / MSTAGE ==="
dd if=$LOG bs=1M skip=4 count=12 2>/dev/null | strings | grep -aE 'HSTAGE|MSTAGE' | head -20

echo
echo "=== 3. devtmpfs / UFS / 存储 ==="
dd if=$LOG bs=1M skip=4 count=12 2>/dev/null | strings | grep -aiE 'devtmpfs|ufshcd|ufs_qcom|scsi host|sd 0:0|mmc' | head -20

echo
echo "=== 4. init / 内核 panic / 我们的 PID1 ==="
dd if=$LOG bs=1M skip=4 count=12 2>/dev/null | strings | grep -aiE 'Run /init|init: |Kernel panic|Attempted to kill init|no working init|Freeing unused kernel' | head -20

echo
echo "=== 5. 内核版本行（确认是我们的还是原厂）==="
dd if=$LOG bs=1M skip=4 count=12 2>/dev/null | strings | grep -a 'Linux version' | head -5

echo
echo "=== 6. userdata / f2fs / loop ==="
dd if=$LOG bs=1M skip=4 count=12 2>/dev/null | strings | grep -aiE 'f2fs|loop[0-9]|userdata|sda14' | head -20
