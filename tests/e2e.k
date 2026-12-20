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
    print("E2E OK");
}
