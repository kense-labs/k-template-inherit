namespace template_inherit;

import std;
import .internal.template_inherit_core;

struct TemplateNode {
    name:      u8[..23] = "",
    parent:    u8[..23] = "",
    body_slot: u8[..63] = "",
}

struct InheritSet {
    nodes: TemplateNode[8] = [TemplateNode { .. }; 8],
    count: i64             = 0,
}

struct ResolvedChain {
    root_name:      u8[..23] = "",
    effective_body: u8[..63] = "",
    chain_len:      i64      = 0,
}

fn inherit_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "template_not_found"; }
    return "inheritance_cycle_detected";
}

fn add_template(set: InheritSet&, name: const u8[:], parent: const u8[:], body: const u8[:]) -> bool {
    if set.count >= 8 || name.len == 0 || name.len > 23 || parent.len > 23 || body.len > 63 {
        return false;
    }
    set.nodes[set.count] = TemplateNode { name: name, parent: parent, body_slot: body };
    set.count += 1;
    return true;
}

fn find_node(set: InheritSet&, name: const u8[:]) -> i64 {
    for i in set.count {
        if set.nodes[i].name[..] == name {
            return i;
        }
    }
    return -1;
}

fn resolve_parent(set: InheritSet&, leaf: const u8[:], out: ResolvedChain&) -> i64 {
    out = ResolvedChain { .. };
    var cur_idx = find_node(set, leaf);
    if cur_idx < 0 {
        return 1;
    }
    var visited:  bool[8]  = [false; 8];
    var eff_body: u8[..63] = "";
    var depth:    i64      = 0;

    while depth < 16 {
        if visited[cur_idx] {
            let cyc_rc: i64 = 2;
            return cyc_rc;
        }
        visited[cur_idx] = true;
        depth += 1;
        if eff_body.len == 0 && set.nodes[cur_idx].body_slot.len > 0 {
            eff_body = set.nodes[cur_idx].body_slot[..];
        }
        let parent_name = set.nodes[cur_idx].parent[..];
        if !template_inherit_core::has_parent(parent_name) {
            out = ResolvedChain { root_name: set.nodes[cur_idx].name[..], effective_body: eff_body[..], chain_len: depth };
            return 0;
        }
        cur_idx = find_node(set, parent_name);
        if cur_idx < 0 {
            return 1;
        }
    }
    return 2;
}
