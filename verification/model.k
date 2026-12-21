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

    // Exercise has_template, is_descendant_of, update_template, remove_template
    var set2 = template_inherit::InheritSet { .. };
    assert(template_inherit::add_template(set2, "root", "", "base"));
    assert(template_inherit::add_template(set2, "leaf", "root", ""));
    let desc = template_inherit::is_descendant_of(set2, "leaf", "root");
    law(idx, true, desc && template_inherit::has_template(set2, "leaf"), desc);
    idx += 1;

    let upd = template_inherit::update_template(set2, "leaf", "root", "new");
    var r2 = template_inherit::ResolvedChain { .. };
    let rc2 = template_inherit::resolve_parent(set2, "leaf", r2);
    law(idx, true, upd && rc2 == 0, r2.effective_body[..] == "new");
    idx += 1;

    let rem = template_inherit::remove_template(set2, "leaf");
    law(idx, true, rem && !template_inherit::has_template(set2, "leaf"), true);
}
