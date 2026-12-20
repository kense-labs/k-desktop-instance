import std;
import desktop_instance from "..";

fn main() {
    var lk = desktop_instance::InstanceLock { .. };
    let r1 = desktop_instance::acquire_instance(lk, 100, 10, 30);
    assert(r1.ok && r1.is_primary && lk.owner_pid == 100);

    let r2 = desktop_instance::acquire_instance(lk, 200, 20, 30);
    assert(!r2.ok && r2.rc == 2 && r2.owner_pid == 100 && lk.forwarded == 1);
    assert(desktop_instance::instance_diagnostic(r2.rc) == "primary_instance_already_running");

    // Take over after lease expiry
    let r3 = desktop_instance::acquire_instance(lk, 200, 50, 30);
    assert(r3.ok && r3.is_primary && lk.owner_pid == 200);
    assert(desktop_instance::instance_diagnostic(0) == "ok");
    assert(desktop_instance::instance_diagnostic(1) == "invalid_pid_or_ttl");
    assert(desktop_instance::instance_diagnostic(2) == "primary_instance_already_running");
    assert(desktop_instance::instance_diagnostic(99) == "unknown_error");
    var cov_sp_1 = desktop_instance::InstanceLock { .. };
    let cov_r_1 = desktop_instance::acquire_instance(cov_sp_1, 0, 10, 30);
    assert(!cov_r_1.ok && cov_r_1.rc == 1);
    let cov_ren = desktop_instance::acquire_instance(lk, 200, 60, 30);
    assert(cov_ren.ok && cov_ren.is_primary && cov_ren.owner_pid == 200 && lk.lease_until_s == 90);
    print("E2E OK");
}
