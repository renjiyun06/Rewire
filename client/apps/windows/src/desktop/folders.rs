//! Display a host's virtual outline without changing the flat directory used
//! for selection, background work, unread replies, or the archive.
use super::*;
use crate::wire::{Change, Edge, Folder, FolderTarget, LayoutRequest, Outline, Session};
use std::{
    collections::HashSet,
    fs,
    path::{Path, PathBuf},
};
mod drag;
mod edit;
mod menu;
pub(super) use drag::{draggable, drop_host, drop_row};
pub(super) use menu::{folder_row, host_row, move_command};

#[derive(Default)]
pub(super) struct State {
    pub(super) folded: HashSet<String>,
    file: Option<PathBuf>,
    pub(super) popup: Option<Target>,
    hovered: Option<String>,
    focused: Option<String>,
    edit: Option<edit::Editor>,
    over: Option<(String, Edge)>,
    pub(super) pending: Option<LayoutRequest>,
}

impl State {
    pub(super) fn editing(&self) -> bool {
        self.edit.is_some()
    }

    pub(super) fn load(dir: &Path) -> Self {
        let file = dir.join("collapsed-groups.json");
        let folded = fs::read(&file)
            .ok()
            .and_then(|raw| serde_json::from_slice(&raw).ok())
            .unwrap_or_default();
        Self {
            file: Some(file),
            folded,
            ..Self::default()
        }
    }

    fn remember(&self) {
        if let Some(file) = &self.file {
            let tmp = file.with_extension("new");
            if let Ok(bytes) = serde_json::to_vec(&self.folded)
                && fs::write(&tmp, bytes)
                    .and_then(|_| fs::rename(&tmp, file))
                    .is_err()
            {
                eprintln!("Could not remember collapsed groups");
            }
        }
    }

    // Host IDs and the account chat section are separate from outline group keys.
    pub(super) fn toggle_section(&mut self, key: &str) {
        if !self.folded.remove(key) {
            self.folded.insert(key.to_owned());
        }
        self.remember();
    }
    pub(super) fn expand_section(&mut self, key: &str) {
        if self.folded.remove(key) {
            self.remember();
        }
    }

    pub(super) fn reveal(&mut self, tree: &Outline, id: &str) {
        let mut changed = false;
        for ancestor in tree.ancestors(tree.parent(id)) {
            changed |= self.folded.remove(&ancestor.id);
        }
        if changed {
            self.remember();
        }
    }

    pub(super) fn dismiss(&mut self) {
        self.popup = None;
        self.hovered = None;
        self.focused = None;
        self.edit = None;
        self.over = None;
        self.pending = None;
    }

    pub(super) fn refresh(&mut self, groups: &[Group]) {
        if self
            .popup
            .as_ref()
            .is_some_and(|t| t.group(groups).is_none())
        {
            self.popup = None;
        }
    }
}

// Bind dialogs, menus and drag sources to the particular host and revision
// displayed when opened. Refreshes cannot redirect an action by row index.
#[derive(Debug, Clone, PartialEq, Eq)]
pub(super) struct Target {
    owner: String,
    id: String,
    binding: Option<String>,
}

impl Target {
    pub(super) fn new(group: &Group, id: &str) -> Self {
        Self {
            owner: agent_id(group).into(),
            id: id.into(),
            binding: group.outline.as_ref().map(|o| o.binding.clone()),
        }
    }
    // Legacy directories still expose host status and session creation.
    // Folder edits and drops additionally require the original outline.
    fn group<'a>(&self, groups: &'a [Group]) -> Option<&'a Group> {
        let (g, main) = locate(groups, &self.owner)?;
        if !main.main || self.binding.as_deref() != g.outline.as_ref().map(|o| o.binding.as_str()) {
            return None;
        }
        (self.id.is_empty()
            || g.outline
                .as_ref()
                .is_some_and(|o| o.folder(&self.id).is_some())
            || g.sessions.iter().any(|s| s.id == self.id))
        .then_some(g)
    }
    fn find<'a>(&self, groups: &'a [Group]) -> Option<(&'a Group, &'a Outline)> {
        let g = self.group(groups)?;
        Some((g, g.outline.as_ref()?))
    }
    fn submit(&self, s: &mut Desktop, change: Change) {
        if s.working || s.archive.showing || !s.ctl.authorized() {
            return;
        }
        let Some(binding) = &self.binding else { return };
        let request = LayoutRequest {
            owner: self.owner.clone(),
            binding: binding.clone(),
            change,
        };
        if let Err(e) = request.check(&s.groups) {
            s.archive.issue = Some(e.to_string());
            return;
        }
        s.folders.edit = None;
        s.folders.popup = None;
        s.archive.issue = None;
        s.working = true;
        s.folders.pending = Some(request.clone());
        s.ctl.request(Action::Organize(request));
    }
}

pub(super) fn received(s: &mut Desktop, tx: &mut Tx, selected: bool) {
    // Only a local action can change the user's scroll position or open ancestors.
    let pending = s.folders.pending.take();
    if s.archive.showing {
        return;
    }
    let (owner, id) = if let Some(r) = &pending {
        let id = match &r.change {
            Change::OrderRow { item, .. } => item,
            Change::GroupSession { session, .. } => session,
            Change::RenameGroup { folder, .. } | Change::MoveGroup { folder, .. } => folder,
            Change::CreateGroup { parent, name } => {
                let Some(node) = locate(&s.groups, &r.owner)
                    .and_then(|(g, _)| g.outline.as_ref())
                    .and_then(|o| {
                        o.folders
                            .iter()
                            .find(|f| !f.project && f.parent == *parent && f.name == *name)
                    })
                else {
                    return;
                };
                &node.id
            }
            Change::DissolveGroup { folder } => {
                if s.folders.folded.remove(folder) {
                    s.folders.remember()
                }
                return;
            }
        };
        (&r.owner, id)
    } else if selected {
        (&s.selected, &s.selected)
    } else {
        return;
    };
    let Some((g, _)) = locate(&s.groups, owner) else {
        return;
    };
    let Some(o) = &g.outline else { return };
    s.folders.reveal(o, id);
    if o.folder(id).is_some() {
        tx.scroll_into_view(format!("folder-{id}"))
    } else {
        tx.scroll_into_view(format!("item-{id}"))
    }
}

pub(super) fn overlay(s: &Desktop) -> Option<El> {
    if let Some(e) = &s.folders.edit {
        return Some(edit::dialog(s, e));
    }
    let t = s.folders.popup.as_ref()?;
    let g = t.group(&s.groups)?;
    Some(menu::popup(s, g, t))
}

#[derive(Clone, Copy)]
pub(super) enum Row<'a> {
    Folder(&'a Folder),
    Session(&'a Session),
    Files(&'a crate::wire::projects::Project),
}
impl<'a> Row<'a> {
    fn id(self) -> &'a str {
        match self {
            Self::Folder(f) => &f.id,
            Self::Session(s) => &s.id,
            Self::Files(p) => &p.id,
        }
    }
}
pub(super) struct Entry<'a> {
    pub(super) kind: Row<'a>,
    pub(super) depth: usize,
    busy: bool,
    current: bool,
}
pub(super) fn indent(depth: usize, width: f32) -> f32 {
    // Preserve room for the name and status even with a deep tree on a narrow rail.
    (depth as f32 * 14.).min((width - 136.).clamp(24., 140.))
}

// All rows use the same icon and text columns. A disclosure arrow fits
// inside the space that sessions and files leave before their icon.
pub(super) const ICON_INSET: f32 = CHAT_NAV_INDENT - CONTROL_ICON;

pub(super) fn arrow(open: bool) -> El {
    row()
        .size(ICON_INSET, CHAT_NAV_HEIGHT)
        .center()
        .child(icon(if open { &CHEVRON_DOWN } else { &FOLDED }, 14.).color(c(SUB)))
}

pub(super) fn branch_header(left: f32, open: bool, glyph: El, title: &str) -> El {
    row()
        .role("button")
        .expanded(open)
        .focusable(true)
        .cursor(rune::Cursor::Pointer)
        .min_w(0.)
        .grow(1.)
        .h(CHAT_NAV_HEIGHT)
        .items_center()
        .pl(left)
        .gap(SPACE_SM)
        .child(row().items_center().child(arrow(open)).child(glyph))
        .child(
            label(title, TYPE_UI, WEIGHT_GROUP, INK)
                .min_w(0.)
                .grow(1.)
                .max_lines(1)
                .help_when_truncated(title),
        )
}

pub(super) fn rows<'a>(
    g: &'a Group,
    archive: bool,
    folded: &HashSet<String>,
    current: Option<&str>,
) -> Vec<Entry<'a>> {
    let flat = |s| Entry {
        kind: Row::Session(s),
        depth: 0,
        busy: false,
        current: false,
    };
    if archive {
        let mut sessions: Vec<_> = g.archived_sessions.iter().collect();
        sessions.sort_by_key(|s| std::cmp::Reverse(s.archived_at));
        return sessions.into_iter().map(flat).collect();
    }
    let Some(o) = &g.outline else {
        let mut sessions: Vec<_> = g.sessions.iter().collect();
        sessions.sort_by_key(|s| std::cmp::Reverse(s.pin_order));
        return sessions.into_iter().map(flat).collect();
    };
    // Same stable fallback as RwNode>>outlineChildrenIn: and the desktop Web UI.
    let mut branches: HashMap<&str, Vec<Row>> = HashMap::new();
    for folder in o.folders.iter().filter(|f| !f.project) {
        branches
            .entry(&folder.parent)
            .or_default()
            .push(Row::Folder(folder));
    }
    for session in &g.sessions {
        let parent = o.members.get(&session.id).map_or("", String::as_str);
        let branch = branches.entry(parent).or_default();
        if parent.is_empty() && session.main {
            branch.insert(0, Row::Session(session))
        } else {
            branch.push(Row::Session(session))
        }
    }
    for (parent, ids) in &o.orders {
        if let Some(children) = branches.get_mut(parent.as_str()) {
            let rank: HashMap<_, _> = ids
                .iter()
                .enumerate()
                .map(|(i, id)| (id.as_str(), i))
                .collect();
            children.sort_by_key(|r| rank.get(r.id()).copied().unwrap_or(ids.len()));
        }
    }
    // Keep project roots after the host's sortable conversations and folders.
    branches
        .entry("")
        .or_default()
        .extend(o.folders.iter().filter(|f| f.project).map(Row::Folder));
    // Propagate selection and running tasks to folded ancestors before pruning hidden rows.
    let mut result: Vec<Entry> = Vec::new();
    let mut stack: Vec<_> = branches
        .remove("")
        .unwrap_or_default()
        .into_iter()
        .rev()
        .map(|r| (r, 0, None))
        .collect();
    let mut parents = Vec::new();
    while let Some((kind, depth, parent)) = stack.pop() {
        let i = result.len();
        if let Row::Folder(f) = kind {
            if f.project
                && let Some(p) = g.projects.iter().find(|p| p.id == f.id)
            {
                // The read-only directory follows all of this project's virtual rows.
                stack.push((Row::Files(p), depth + 1, Some(i)));
            }
            for child in branches
                .remove(f.id.as_str())
                .unwrap_or_default()
                .into_iter()
                .rev()
            {
                stack.push((child, depth + 1, Some(i)));
            }
        }
        parents.push(parent);
        result.push(Entry {
            kind,
            depth,
            busy: matches!(kind, Row::Session(s) if g.ready && !s.paused && s.waiting == 0 && (s.busy || s.pending)),
            current: current == Some(kind.id()),
        });
    }
    for (i, parent) in parents.into_iter().enumerate().rev() {
        if let Some(index) = parent {
            result[index].busy |= result[i].busy;
            result[index].current |= result[i].current;
        }
    }
    let mut hidden_below = usize::MAX;
    result.retain(|entry| {
        if entry.depth > hidden_below {
            return false;
        }
        hidden_below = if matches!(entry.kind,Row::Folder(f) if folded.contains(&f.id)) {
            entry.depth
        } else {
            usize::MAX
        };
        true
    });
    result
}
