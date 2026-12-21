namespace template_inherit_core;

import std;

inline fn has_parent(p: const u8[:]) -> bool {
    return p.len > 0;
}
