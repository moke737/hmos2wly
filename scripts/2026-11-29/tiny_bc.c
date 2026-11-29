/* tiny_bc: prove that a custom /init in this boot image ever runs.
 * Writes a marker into the misc partition (TWRP-readable) and parks.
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

#define AT_FDCWD (-100)
#define O_RDONLY 0
#define O_WRONLY 01
#define O_DIRECTORY 0200000

static char out[1024];
static int olen;

static long slen(const char *s)
{
	long n = 0;

	while (s[n])
		n++;
	return n;
}

static void w(const char *s)
{
	long n = slen(s);
	long i;

	for (i = 0; i < n && olen < 1000; i++)
		out[olen++] = s[i];
}

static const char *n2s(long v)
{
	static char nb[24];
	int i = 23;

	nb[23] = 0;
	if (v < 0) {
		nb[22] = '0';
		return "-?";
	}
	if (v == 0) {
		nb[22] = '0';
		return &nb[22];
	}
	while (v > 0 && i > 1) {
		nb[--i] = (char)('0' + (v % 10));
		v /= 10;
	}
	return &nb[i];
}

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

struct ent {
	u64 ino;
	s64 off;
	unsigned short reclen;
	unsigned char type;
	char name[256];
};

static int find_part(const char *part, char *outp, int outsz)
{
	long dfd = sys(56, AT_FDCWD, (long)"/sys/class/block", O_RDONLY | O_DIRECTORY, 0, 0, 0);
	char dbuf[2048];
	char want[96];
	long n;
	int i = 0;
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
			char p[160], ub[1024];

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
				while (e->name[j] && k < 140)
					p[k++] = e->name[j++];
				j = 0;
				while (p2[j] && k < 158)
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

void _start(void)
{
	char dev[64];
	long r;
	int fd;

	w("TINYBC-1 start\n");

	sys(40, (long)"proc", (long)"/proc", (long)"proc", 0, 0, 0);
	sys(40, (long)"sysfs", (long)"/sys", (long)"sysfs", 0, 0, 0);
	r = sys(40, (long)"devtmpfs", (long)"/dev", (long)"devtmpfs", 0, (long)"mode=0755", 0);
	w("TINYBC-2 devmount=");
	w(n2s(r));
	w("\n");

	if (find_part("misc", dev, sizeof(dev)) == 0) {
		w("TINYBC-3 misc=");
		w(dev);
		w("\n");
		fd = sys(56, AT_FDCWD, (long)dev, O_WRONLY, 0, 0, 0);
		w("TINYBC-4 open=");
		w(n2s(fd));
		w("\n");
		if (fd >= 0) {
			long n2 = sys(68, fd, (long)out, olen, 0x8000L, 0, 0);

			w("TINYBC-5 write=");
			w(n2s(n2));
			w("\n");
			sys(68, fd, (long)out, olen, 0x8000L, 0, 0);
			sys(57, fd, 0, 0, 0, 0, 0);
		}
	} else {
		w("TINYBC-3 misc NOT FOUND\n");
	}
	{
		long n2;

		fd = sys(56, AT_FDCWD, (long)"/data/tinybc.txt", O_WRONLY | 0100 | 01000, 0644, 0, 0);
		if (fd >= 0) {
			n2 = sys(64, fd, (long)out, olen, 0, 0, 0);
			(void)n2;
			sys(57, fd, 0, 0, 0, 0, 0);
		}
	}

	for (;;) {
		struct { long sec; long nsec; } ts = { 5, 0 };

		sys(101, (long)&ts, 0, 0, 0, 0, 0);
	}
}
