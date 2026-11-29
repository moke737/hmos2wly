#!/usr/bin/env python3
"""Apply the missing access-token/binder-sender-info hunks to the 5.10 tree."""
import io
import sys

K = "/root/sm8450-kernel"


def patch_file(path, replacements):
    p = K + path
    with io.open(p, encoding="utf-8", errors="surrogateescape") as f:
        s = f.read()
    for old, new, required in replacements:
        if old not in s:
            if required:
                print("MISS in %s: %r" % (path, old[:60]))
                return False
            print("skip (not found) in %s: %r" % (path, old[:60]))
            continue
        s = s.replace(old, new, 1)
    with io.open(p, "w", encoding="utf-8", errors="surrogateescape") as f:
        f.write(s)
    print("patched %s" % path)
    return True


# ---------------------------------------------------------------- binder_thread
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

# ----------------------------------------------------------- binder_transaction
old_txn = """	spinlock_t lock;
	ANDROID_VENDOR_DATA(1);
	ANDROID_OEM_DATA_ARRAY(1, 2);
};"""

new_txn = """	spinlock_t lock;
#ifdef CONFIG_ACCESS_TOKENID
	u64 sender_tokenid;
	u64 first_tokenid;
#endif
	ANDROID_VENDOR_DATA(1);
	ANDROID_OEM_DATA_ARRAY(1, 2);
};"""

# --------------------------------------------------------- binder_thread_read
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
			trd->sender_pid = 0;
#ifdef CONFIG_BINDER_SENDER_INFO
			binder_inner_proc_lock(thread->proc);
			thread->sender_pid_nr = 0;
			binder_inner_proc_unlock(thread->proc);
#endif
		}"""

ok1 = patch_file("/drivers/android/binder_internal.h", [
    (old_thread, new_thread, True),
    (old_txn, new_txn, True),
])
ok2 = patch_file("/drivers/android/binder.c", [
    (old_read, new_read, True),
])

print("RESULT:", "OK" if (ok1 and ok2) else "FAILED")
sys.exit(0 if (ok1 and ok2) else 1)
