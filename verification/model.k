import std;
import template_inherit from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for mode in 6 {
        for override_body in 2 {
            for extra in 2 {
                var set = template_inherit::InheritSet { .. };
                let body = if override_body == 1 { "child" } else { "" };
                if mode == 0 {
                    assert(template_inherit::add_template(set, "root", "", "base"));
                } else if mode == 1 {
                    assert(template_inherit::add_template(set, "root", "", "base"));
                    assert(template_inherit::add_template(set, "leaf", "root", body));
                } else if mode == 2 {
                    assert(template_inherit::add_template(set, "root", "", "base"));
                    assert(template_inherit::add_template(set, "mid", "root", ""));
                    assert(template_inherit::add_template(set, "leaf", "mid", body));
                } else if mode == 3 {
                    // self-cycle
                    assert(template_inherit::add_template(set, "leaf", "leaf", body));
                } else if mode == 4 {
                    // 2-cycle
                    assert(template_inherit::add_template(set, "leaf", "mid", body));
                    assert(template_inherit::add_template(set, "mid", "leaf", "m"));
                } else {
                    // dangling parent
                    assert(template_inherit::add_template(set, "leaf", "missing", body));
                }
                let start = if mode == 0 { "root" } else { "leaf" };
                let expected = mode <= 2;
                var res = template_inherit::ResolvedChain { .. };
                let rc = template_inherit::resolve_parent(set, start, res);
                let actual = rc == 0;
                let want_body = if mode == 0 || override_body == 0 { "base" } else { "child" };
                let post = if expected {
                    res.root_name[..] == "root" && res.effective_body[..] == want_body && res.chain_len == mode + 1
                } else {
                    res.chain_len == 0 && rc != 0
                };
                let _ = extra;
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
}
