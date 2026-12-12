import std;
import observe_tail from "..";
import os;
fn main() {
    let dir = str("tail-", random_seed()); assert(make_dir(dir)); defer delete_dir(dir);
    let p = str(dir, "/agent.log"); let old = str(p, ".1"); var c = observe_tail::Cursor { .. }; var out = str("");
    assert(write_file(p, "abc\npar") && observe_tail::follow_file(p, 0, 1, 16, c, out) == 0 && out[..] == "abc\n");
    assert(append_file(p, "t\n") && rename_file(p, old) && write_file(p, "new\n"));
    assert(observe_tail::follow_file(p, 1, 1, 8, c, out) == 2 && c.offset == 4 && out.len == 4);
    assert(observe_tail::follow_file(p, 1, 1, 9, c, out) == 0 && out[..] == "abc\npart\n" && c.generation == 1);
    assert(observe_tail::follow_file(p, 1, 1, 20, c, out) == 0 && out[..] == "abc\npart\nnew\n" && c.records == 3);
    assert(observe_tail::follow_file(p, 1, 1, 20, c, out) == 0 && out.len == 13);
    assert(write_file(p, "bad\n") && observe_tail::follow_file(p, 1, 1, 20, c, out) == 4 && c.records == 3);
    assert(observe_tail::follow_file(p, 3, 1, 20, c, out) == 5 && c.generation == 1);
    assert(delete_file(p) && delete_file(old)); print("E2E OK");
}
