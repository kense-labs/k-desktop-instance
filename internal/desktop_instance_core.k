namespace desktop_instance_core;

inline fn is_stale(now_s: i64, lease_until_s: i64) -> bool {
    return now_s > lease_until_s;
}
