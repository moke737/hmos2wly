#!/usr/bin/env python3
"""Apply the access-token / binder-sender-info struct changes to the official
OnePlus tree (5.10 layout is identical to LineageOS)."""
import io
import sys

C = "/root/kp16/kernel_platform/common"


def patch(path, pairs):
    p = C + path
    s = io.open(p, encoding="utf-8", errors="surrogateescape").read()
    ok = True
    for old, new, required in pairs:
        if old not in s:
            print(("MISS " if required else "skip ") + path + ": " + repr(old[:50]))
            if required:
                ok = False
            continue
        s = s.replace(old, new, 1)
        print("  ok  " + path + ": " + repr(old[:40]))
    io.open(p, "w", encoding="utf-8", errors="surrogateescape").write(s)
    return ok


print("=== binder_internal.h ===")
old_thread = """	atomic_t tmp_ref;
	bool is_dead;
	struct task_struct *task;
};"""

new_thread = """	atomic_t tmp_ref;
	bool is_dead;
	struct task_struct *task;
#ifdef CONFIG_ACCESS_TOKENID
	struct access_token tokens;
#endif
#ifdef CONFIG_BINDER_SENDER_INFO
	__u64 sender_pid_nr;
#endif
};

#ifdef CONFIG_ACCESS_TOKENID
#define ENABLE_ACCESS_TOKENID 1
#else
#define ENABLE_ACCESS_TOKENID 0
#endif
#ifdef CONFIG_BINDER_SENDER_INFO
#define ENABLE_BINDER_SENDER_INFO 1
#else
#define ENABLE_BINDER_SENDER_INFO 0
#endif
#define BINDER_CURRENT_FEATURE_SET \\
	((ENABLE_ACCESS_TOKENID << 0) | (ENABLE_BINDER_SENDER_INFO << 2))"""

old_txn = """	spinlock_t lock;
	ANDROID_VENDOR_DATA(1);
	ANDROID_OEM_DATA_ARRAY(1, 2);
};"""

new_txn = """	spinlock_t lock;
#ifdef CONFIG_ACCESS_TOKENID
	u64 sender_tokenid;
	u64 first_tokenid;
#endif
	/* OpenHarmony: one-way transactions still report the sender pid */
	pid_t async_from_pid;
	pid_t async_from_tid;
	ANDROID_VENDOR_DATA(1);
	ANDROID_OEM_DATA_ARRAY(1, 2);
};"""

ok1 = patch("/drivers/android/binder_internal.h", [
    (old_thread, new_thread, True),
    (old_txn, new_txn, True),
])

print("=== binder.c ===")
old_read = """			trd->sender_pid =
				task_tgid_nr_ns(sender,
						task_active_pid_ns(current));
			trace_android_vh_sync_txn_recvd(thread->task, t_from->task);
		} else {
			trd->sender_pid = 0;
		}"""

new_read = """			trd->sender_pid =
				task_tgid_nr_ns(sender,
						task_active_pid_ns(current));
#ifdef CONFIG_BINDER_SENDER_INFO
			binder_inner_proc_lock(thread->proc);
			thread->sender_pid_nr = task_tgid_nr(sender);
			binder_inner_proc_unlock(thread->proc);
#endif
			trace_android_vh_sync_txn_recvd(thread->task, t_from->task);
		} else {
			trd->sender_pid = t->async_from_pid;
#ifdef CONFIG_BINDER_SENDER_INFO
			binder_inner_proc_lock(thread->proc);
			thread->sender_pid_nr = t->async_from_pid;
			binder_inner_proc_unlock(thread->proc);
#endif
		}"""

ok2 = patch("/drivers/android/binder.c", [
    (old_read, new_read, True),
])

print("RESULT:", "OK" if (ok1 and ok2) else "FAILED")
sys.exit(0 if (ok1 and ok2) else 1)
