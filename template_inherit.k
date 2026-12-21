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

inline fn inherit_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "template_not_found"; }
    return "inheritance_cycle_detected";
}

fn add_template(set: InheritSet&, name: const u8[:], parent: const u8[:], body: const u8[:]) -> bool {
    if set.count >= 8 || name.len == 0 || name.len > 23 || parent.len > 23 || body.len > 63 {
        return false;
    }
    set.nodes[(set.count) & 7] = TemplateNode { name: name, parent: parent, body_slot: body };
    set.count += 1;
    return true;
}

inline fn find_node(set: InheritSet&, name: const u8[:]) -> i64 {
    for i in set.count {
        if set.nodes[(i) & 7].name[..] == name {
            return i;
        }
    }
    return -1;
}

inline fn has_template(set: InheritSet&, name: const u8[:]) -> bool {
    return find_node(set, name) >= 0;
}

fn update_template(set: InheritSet&, name: const u8[:], parent: const u8[:], body: const u8[:]) -> bool {
    if name.len == 0 || name.len > 23 || parent.len > 23 || body.len > 63 {
        return false;
    }
    let idx = find_node(set, name);
    if idx >= 0 {
        set.nodes[idx & 7] = TemplateNode { name: name, parent: parent, body_slot: body };
        return true;
    }
    return add_template(set, name, parent, body);
}

fn remove_template(set: InheritSet&, name: const u8[:]) -> bool {
    let idx = find_node(set, name);
    if idx < 0 {
        return false;
    }
    let last = set.count - 1;
    if idx != last {
        set.nodes[idx & 7] = set.nodes[last & 7];
    }
    set.count = last;
    return true;
}

fn is_descendant_of(set: InheritSet&, leaf: const u8[:], ancestor: const u8[:]) -> bool {
    var cur_idx = find_node(set, leaf);
    if cur_idx < 0 {
        return false;
    }
    var visited_mask: i64 = 0;
    loop {
        let bit: i64 = 1 << (cur_idx & 7);
        if (visited_mask & bit) != 0 {
            return false;
        }
        visited_mask |= bit;
        if set.nodes[cur_idx & 7].name[..] == ancestor {
            return true;
        }
        let parent_name = set.nodes[cur_idx & 7].parent[..];
        if !template_inherit_core::has_parent(parent_name) {
            return false;
        }
        cur_idx = find_node(set, parent_name);
        if cur_idx < 0 {
            return false;
        }
    }
}

fn resolve_parent(set: InheritSet&, leaf: const u8[:], out: ResolvedChain&) -> i64 {
    out.root_name = "";
    out.effective_body = "";
    out.chain_len = 0;
    var cur_idx = find_node(set, leaf);
    if cur_idx < 0 {
        return 1;
    }
    var visited_mask: i64 = 0;
    var eff_idx: i64 = -1;
    var depth: i64 = 0;

    loop {
        let slot = cur_idx & 7;
        let bit: i64 = 1 << slot;
        if (visited_mask & bit) != 0 {
            return 2;
        }
        visited_mask |= bit;
        depth += 1;
        if eff_idx < 0 && set.nodes[slot].body_slot.len > 0 {
            eff_idx = slot;
        }
        let parent_name = set.nodes[slot].parent[..];
        if !template_inherit_core::has_parent(parent_name) {
            out.root_name = set.nodes[slot].name[..];
            if eff_idx >= 0 {
                out.effective_body = set.nodes[eff_idx & 7].body_slot[..];
            }
            out.chain_len = depth;
            return 0;
        }
        cur_idx = find_node(set, parent_name);
        if cur_idx < 0 {
            return 1;
        }
    }
}
