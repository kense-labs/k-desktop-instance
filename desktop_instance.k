namespace desktop_instance;

import std;
import .internal.desktop_instance_core;

struct InstanceLock {
    owner_pid:     i64 = 0,
    lease_until_s: i64 = 0,
    forwarded:     i64 = 0,
}

struct AcquireResult {
    ok:         bool = false,
    rc:         i64  = 0,
    is_primary: bool = false,
    owner_pid:  i64  = 0,
}

inline fn instance_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_pid_or_ttl"; }
    if rc == 2 { return "primary_instance_already_running"; }
    return "unknown_error";
}

inline fn acquire_instance(lock: InstanceLock&, pid: i64, now_s: i64, ttl_s: i64) -> AcquireResult {
    if pid <= 0 || now_s < 0 || ttl_s <= 0 {
        return AcquireResult { ok: false, rc: 1, .. };
    }
    let stale = desktop_instance_core::is_stale(now_s, lock.lease_until_s);
    if lock.owner_pid > 0 && !stale {
        if lock.owner_pid == pid {
            lock.lease_until_s = now_s + ttl_s;
            return AcquireResult { ok: true, rc: 0, is_primary: true, owner_pid: pid };
        }
        lock.forwarded += 1;
        return AcquireResult { ok: false, rc: 2, is_primary: false, owner_pid: lock.owner_pid };
    }
    lock.owner_pid = pid;
    lock.lease_until_s = now_s + ttl_s;
    return AcquireResult { ok: true, rc: 0, is_primary: true, owner_pid: pid };
}
