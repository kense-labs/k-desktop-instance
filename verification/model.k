import std;
import desktop_instance from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for own_i in 0..2 {
        for pid_i in 0..3 {
            for now_i in 0..4 {
                let own = if own_i == 0 { 0 } else { 10 };
                let pid = if pid_i == 0 { 0 } else if pid_i == 1 { 10 } else { 20 };
                let now = now_i * 15;
                var lk = desktop_instance::InstanceLock { owner_pid: own, lease_until_s: 20, forwarded: 0 };
                let stale = now > 20;
                let exp = pid > 0 && (own == 0 || stale || own == pid);
                let r = desktop_instance::acquire_instance(lk, pid, now, 30);
                let post = if exp {
                    r.rc == 0 && r.is_primary && lk.owner_pid == pid && lk.lease_until_s == now + 30
                } else {
                    r.rc > 0 && !r.is_primary && lk.owner_pid == own
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
