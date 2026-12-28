//! Use the same host labels in the directory, title bar, and notifications.
use rewire_core::wire::Group;

// Every online agent has a main session. Its ID is stable across renames
// and independent of directory order. It is never used as a send binding.
pub(crate) fn agent_id(g: &Group) -> &str {
    g.sessions
        .iter()
        .find(|s| s.main)
        .or_else(|| g.sessions.first())
        .map_or("", |s| s.id.as_str())
}
pub(crate) fn agent_title(groups: &[Group], g: &Group) -> String {
    let id = agent_id(g);
    let peers = groups
        .iter()
        .filter(|other| other.agent == g.agent && agent_id(other) != id);
    if peers.clone().next().is_none() {
        return g.agent.clone();
    }
    if g.local {
        return format!("{} · 本机", g.agent);
    }
    // Take the shortest distinctive tail, even for time-ordered session IDs.
    let mut tail = id;
    for (start, _) in id.char_indices().rev().skip(3) {
        tail = &id[start..];
        if !peers
            .clone()
            .any(|other| !other.local && agent_id(other).ends_with(tail))
        {
            break;
        }
    }
    format!("{} · {}", g.agent, tail)
}
