import std;
import template_inherit from "..";

fn main() {
    var set = template_inherit::InheritSet { .. };
    assert(template_inherit::add_template(set, "base", "", "default"));
    assert(template_inherit::add_template(set, "mid", "base", ""));
    assert(template_inherit::add_template(set, "child", "mid", "custom"));
    assert(template_inherit::add_template(set, "c1", "c2", "a"));
    assert(template_inherit::add_template(set, "c2", "c1", "b"));

    var res = template_inherit::ResolvedChain { .. };
    assert(template_inherit::resolve_parent(set, "child", res) == 0);
    assert(res.root_name[..] == "base" && res.effective_body[..] == "custom" && res.chain_len == 3);

    assert(template_inherit::resolve_parent(set, "mid", res) == 0 && res.effective_body[..] == "default");

    let rc_c = template_inherit::resolve_parent(set, "c1", res);
    assert(rc_c == 2 && template_inherit::inherit_diagnostic(rc_c) == "inheritance_cycle_detected");

    // Invalid add_template, missing leaf & missing parent
    assert(!template_inherit::add_template(set, "", "", ""));
    assert(template_inherit::resolve_parent(set, "missing", res) == 1);
    assert(template_inherit::add_template(set, "orphan", "ghost", "x"));
    assert(template_inherit::resolve_parent(set, "orphan", res) == 1);
    print("E2E OK");
}
