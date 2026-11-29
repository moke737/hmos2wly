#!/bin/sh
# Scan the whole logdump for our kernel's log (version 5.10.237 / hmos-negroni).
LOG=/dev/block/by-name/logdump
OUT=/tmp/scan.txt

echo "=== 扫描 512 MB（分段）==="
: > $OUT
i=0
while [ $i -lt 512 ]; do
	dd if=$LOG bs=1M skip=$i count=16 2>/dev/null >> $OUT
	i=$((i+16))
	echo -n "."
done
echo
echo "  扫描完成: $(wc -c < $OUT) 字节"

echo
echo "=== 找 5.10.237 ==="
strings -n 12 $OUT | grep -a 'Linux version 5.10.237' | head -3
echo
echo "=== 找 hmos-negroni（我们的 preinit）==="
strings -n 10 $OUT | grep -a 'hmos-negroni' | head -30
echo
echo "=== 找 237 内核的其他标记 ==="
strings -n 10 $OUT | grep -a '5\.10\.237' | head -5
echo
echo "=== 找 MSTAGE / HSTAGE ==="
strings -n 8 $OUT | grep -aE 'MSTAGE|HSTAGE' | head -20
