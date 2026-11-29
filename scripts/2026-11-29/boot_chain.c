/* boot_chain.c - /init wrapper that proves the boot chain executes.
 *
 *  1. mounts /proc /sys /dev (same as the real preinit)
 *  2. finds the misc partition through /sys/class/block
 *  3. writes a breadcrumb into misc at 0x8000 after every step
 *  4. execs /init.real (the real preinit) so the port can continue
 *
 * Compiled with -nostdlib so it cannot depend on anything in the initramfs.
 *
 * NOTE: on aarch64 O_DIRECTORY is 0040000 (the x86 value 0200000 is wrong and
 * makes open() fail with EINVAL - that bug cost a whole day).
 */
typedef unsigned long u64;
typedef long s64;

static long sys(long n, long a, long b, long c, long d, long e, long f)
{
	register long x8 __asm__("x8") = n;
	register long x0 __asm__("x0") = a;
	register long x1 __asm__("x1") = b;
	register long x2 __asm__("x2") = c;
	register long x3 __asm__("x3") = d;
	register long x4 __asm__("x4") = e;
	register long x5 __asm__("x5") = f;
	__asm__ volatile("svc #0" : "+r"(x0)
			 : "r"(x8), "r"(x1), "r"(x2), "r"(x3), "r"(x4), "r"(x5)
			 : "memory");
	return x0;
}

#define AT_FDCWD   (-100)
#define O_RDONLY   0
#define O_WRONLY   01
#define O_DIRECTORY 0040000     /* aarch64! */
#define MS_NOSUID  2
#define MS_NODEV   4

static long slen(const char *s)
{
	long n = 0;

	while (s[n])
		n++;
	return n;
}

static void say(const char *s)
{
	sys(64, 1, (long)s, slen(s), 0, 0, 0);
}

struct ent {
	u64 ino;
	s64 off;
	unsigned short reclen;
	unsigned char type;
	char name[256];
};

static int readtext(const char *path, char *buf, int size)
{
	long fd = sys(56, AT_FDCWD, (long)path, O_RDONLY, 0, 0, 0);
	long n;

	if (fd < 0)
		return -1;
	n = sys(63, fd, (long)buf, size - 1, 0, 0, 0);
	sys(57, fd, 0, 0, 0, 0, 0);
	if (n < 0)
		return -1;
	buf[n] = 0;
	return (int)n;
}

static int find_part(const char *part, char *outp, int outsz)
{
	long dfd = sys(56, AT_FDCWD, (long)"/sys/class/block", O_RDONLY | O_DIRECTORY, 0, 0, 0);
	char dbuf[4096];
	char want[96];
	int i = 0;
	long n;
	const char *pre = "PARTNAME=";

	if (dfd < 0)
		return -1;
	while (pre[i]) {
		want[i] = pre[i];
		i++;
	}
	{
		int j = 0;

		while (part[j] && i < 90)
			want[i++] = part[j++];
	}
	want[i++] = '\n';
	want[i] = 0;

	for (;;) {
		long off = 0;

		n = sys(61, dfd, (long)dbuf, sizeof(dbuf), 0, 0, 0);
		if (n <= 0)
			break;
		while (off < n) {
			struct ent *e = (struct ent *)(dbuf + off);
			char p[200], ub[1024];

			if (e->reclen == 0)
				break;
			if (e->name[0] != '.') {
				int k = 0, j = 0;
				const char *p1 = "/sys/class/block/";
				const char *p2 = "/uevent";

				while (p1[k]) {
					p[k] = p1[k];
					k++;
				}
				while (e->name[j] && k < 170)
					p[k++] = e->name[j++];
				j = 0;
				while (p2[j] && k < 198)
					p[k++] = p2[j++];
				p[k] = 0;
				if (readtext(p, ub, sizeof(ub)) > 0) {
					int wi = 0, ui;

					for (ui = 0; ub[ui]; ui++) {
						if (ub[ui] == want[wi]) {
							wi++;
							if (!want[wi]) {
								int m = 0, q = 0;
								const char *d = "/dev/";

								while (d[m]) {
									outp[m] = d[m];
									m++;
								}
								while (e->name[q] && m < outsz - 1)
									outp[m++] = e->name[q++];
								outp[m] = 0;
								sys(57, dfd, 0, 0, 0, 0, 0);
								return 0;
							}
						} else {
							wi = (ub[ui] == want[0]) ? 1 : 0;
						}
					}
				}
			}
			off += e->reclen;
		}
	}
	sys(57, dfd, 0, 0, 0, 0, 0);
	return -1;
}

static int misc_fd = -1;

static void bc(long seq, const char *msg)
{
	char line[128];
	int p = 0;
	long v;
	const char *tag = "CHAIN";
	long q = 0;

	if (misc_fd < 0)
		return;
	while (tag[p]) {
		line[p] = tag[p];
		p++;
	}
	line[p++] = '[';
	/* 4-digit sequence number */
	v = seq;
	line[p++] = (char)('0' + (v / 1000) % 10);
	line[p++] = (char)('0' + (v / 100) % 10);
	line[p++] = (char)('0' + (v / 10) % 10);
	line[p++] = (char)('0' + v % 10);
	line[p++] = ']';
	line[p++] = ' ';
	while (msg[q] && p < 120)
		line[p++] = msg[q++];
	line[p++] = '\n';
	/* offset 0x8000 + (seq % 16) * 256 keeps a small ring of records */
	sys(68, misc_fd, (long)line, p, 0x8000L + (seq % 16) * 256, 0, 0);
}

void _start(void)
{
	char dev[64];
	long r;

	say("CHAIN start\n");
	sys(40, (long)"proc", (long)"/proc", (long)"proc", 0, 0, 0);
	say("CHAIN proc mounted\n");
	sys(40, (long)"sysfs", (long)"/sys", (long)"sysfs", 0, 0, 0);
	say("CHAIN sysfs mounted\n");
	r = sys(40, (long)"devtmpfs", (long)"/dev", (long)"devtmpfs", 0, (long)"mode=0755", 0);
	say("CHAIN devtmpfs mounted\n");

	if (find_part("misc", dev, sizeof(dev)) == 0) {
		say("CHAIN misc found\n");
		misc_fd = (int)sys(56, AT_FDCWD, (long)dev, O_WRONLY, 0, 0, 0);
		say("CHAIN misc opened\n");
		bc(1, "start");
		bc(2, "proc+sys+dev mounted");
		if (misc_fd >= 0) {
			bc(3, dev);
			say("CHAIN misc written\n");
		}
	} else {
		say("CHAIN misc NOT FOUND\n");
	}

	/* hand over to the real preinit */
	say("CHAIN exec /init.real\n");
	bc(4, "exec /init.real");
	r = sys(221, (long)"/init.real", (long)0, 0, 0, 0, 0);   /* execve */
	say("CHAIN exec failed\n");
	bc(5, "exec FAILED");
	r = sys(221, (long)"/bin/sh", (long)0, 0, 0, 0, 0);

	for (;;) {
		struct { long sec; long nsec; } ts = { 5, 0 };

		sys(101, (long)&ts, 0, 0, 0, 0, 0);
	}
}
