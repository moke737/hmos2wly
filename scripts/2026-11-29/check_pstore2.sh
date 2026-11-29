#!/bin/sh
echo "=== pstore 挂载 ==="
mount -t pstore pstore /sys/fs/pstore 2>/dev/null
ls -la /sys/fs/pstore/ 2>/dev/null
echo
echo "=== 文件大小 ==="
for f in /sys/fs/pstore/*; do
	if [ -f "$f" ]; then
		echo "$f : $(wc -c < "$f") bytes"
	fi
done
echo
echo "=== console-ramoops（前 40 行）==="
head -40 /sys/fs/pstore/console-ramoops 2>/dev/null || echo "(无)"
echo
echo "=== console-ramoops-0（前 40 行）==="
head -40 /sys/fs/pstore/console-ramoops-0 2>/dev/null || echo "(无)"
echo
echo "=== dmesg-ramoops-0（前 20 行）==="
head -20 /sys/fs/pstore/dmesg-ramoops-0 2>/dev/null || echo "(无)"
echo
echo "=== 当前内核（TWRP）版本 ==="
cat /proc/version 2>/dev/null
