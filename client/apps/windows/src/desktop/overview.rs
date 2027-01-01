//! A view over the existing directory. Navigation and receipts use stable
//! identifiers; neither paths nor the current highlight identify a session.
use super::*;
use crate::account::chats::{Outcome, Query, Reply, ResultNote};
use crate::wire::Session;
use std::{
    cell::Cell,
    collections::HashSet,
    time::{Duration, SystemTime, UNIX_EPOCH},
};

mod ui;
pub(super) use ui::{bar, panel};

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub(super) enum Bucket {
    Attention,
    Unread,
    Active,
}

#[derive(Default)]
pub(super) struct Panel {
    pub(super) open: bool,
    pub(super) jump: Option<String>,
    pub(super) next: f64,
    pub(super) disconnected: bool,
    pub(super) uncertain: HashMap<String, String>,
    interrupted: HashSet<String>,
    unread: HashMap<String, Vec<ResultNote>>,
    visible: HashSet<String>,
    reading: Cell<bool>,
    pending: bool,
    unavailable: bool,
    offset: usize,
}

fn busy(t: &Session) -> bool {
    !t.paused && (t.busy || t.pending || t.waiting > 0)
}

impl Panel {
    pub(super) fn directory(&mut self, previous: &[Group], groups: &[Group]) {
        // A disconnected host may report an empty queue until it reconnects.
        // Preserve the last *confirmed* active rows, never infer completion.
        for g in previous.iter().filter(|g| g.ready) {
            for t in g.sessions.iter().filter(|t| busy(t)) {
                if locate(groups, &t.id).is_some_and(|(g, _)| !g.ready) {
                    self.interrupted.insert(t.id.clone());
                }
            }
        }
        self.interrupted.retain(|key| {
            locate(groups, key).is_some_and(|(g, t)| !g.ready && t.archived_at.is_none())
        });
        self.disconnected = false;
    }
    pub(super) fn leave(&mut self) {
        self.visible.clear();
        self.jump = None;
        self.reading.set(false);
    }
    pub(super) fn hide(&mut self) {
        self.open = false;
        self.leave();
    }
    pub(super) fn has_updates(&self) -> bool {
        !self.unread.is_empty() || !self.uncertain.is_empty() || !self.interrupted.is_empty()
    }
    pub(super) fn first_unread(&self, id: &str) -> Option<String> {
        self.notes(id).first().map(|note| note.id.clone())
    }
    fn notes(&self, id: &str) -> &[ResultNote] {
        self.unread.get(id).map_or(&[], Vec::as_slice)
    }
    fn flags(&self, g: &Group, t: &Session) -> Flags {
        let notes = self.notes(&t.id);
        let lost = self.disconnected || !g.ready;
        let issue = if self.uncertain.contains_key(&t.id) {
            Some("发送待确认")
        } else if self.interrupted.contains(&t.id) || (lost && busy(t)) {
            Some("断线前处理中")
        } else if notes.iter().any(|n| n.failed) {
            Some("任务未完成")
        } else {
            None
        };
        Flags {
            unread: notes.iter().any(|n| !n.failed),
            active: busy(t) && !lost,
            issue,
        }
    }
}

pub(super) fn focus(s: &Desktop, focused: bool) {
    s.overview.reading.set(
        focused
            && s.in_chat()
            && !s.overview.open
            && s.menu.is_none()
            && s.departure.is_none()
            && s.appearance.is_none()
            && s.editor.is_none()
            && s.context.is_none()
            && !s.usage_open
            && !s.projects.editing()
            && !s.folders.editing()
            && s.folders.popup.is_none()
            && s.archive.menu.is_none()
            && !s.files.viewing(),
    );
}

pub(super) fn observe(reply: El, turn: &Turn) -> El {
    if turn.id.is_empty() || !matches!(turn.state.as_str(), "completed" | "failed") {
        return reply;
    }
    let id = turn.id.clone();
    // A stable observer also distinguishes a retried turn at the same row index.
    col()
        .key(format!("seen-{id}"))
        .w_full()
        .child(reply)
        .on_visible(move |s: &mut Desktop, on, tx| {
            if on {
                s.overview.visible.insert(id.clone());
                if s.overview.notes(&s.selected).iter().any(|n| n.id == id) {
                    s.overview.next = 0.;
                }
                tx.wake_after(Duration::from_millis(400));
            } else {
                s.overview.visible.remove(&id);
            }
        })
}

pub(super) fn reveal(s: &mut Desktop, tx: &mut Tx) {
    let Some(target) = s.overview.jump.as_ref() else {
        return;
    };
    if s.turns
        .iter()
        .any(|turn| turn.id == *target && !turn.answer.is_empty())
    {
        tx.scroll_center_in_instant(format!("turns-{}", s.selected), format!("seen-{target}"));
        s.overview.jump = None;
    } else if !s.working && s.binding.is_some() {
        s.overview.jump = None;
    }
}

fn acknowledgements(s: &Desktop) -> Vec<String> {
    let p = &s.overview;
    if !p.reading.get() || p.open || p.jump.is_some() || !s.in_chat() || s.binding.is_none() {
        return vec![];
    }
    p.notes(&s.selected)
        .iter()
        .filter(|note| p.visible.contains(&note.id))
        .take(16)
        .map(|n| n.id.clone())
        .collect()
}

pub(super) fn poll(s: &mut Desktop, now: f64, tx: &mut Tx) {
    if s.login.name().is_none() || s.ctl.closing() || s.overview.pending {
        return;
    }
    let due = s.overview.next;
    if now < due {
        tx.wake_at(due);
        return;
    }
    let seen = acknowledgements(s);
    let p = &mut s.overview;
    // The account route caps a message at 2048 bytes. Rotate through lost
    // acknowledgements, without starving other sessions or replaying a send.
    let n = p.uncertain.len();
    let check = p
        .uncertain
        .iter()
        .cycle()
        .skip(p.offset)
        .take(n.min(8))
        .map(|(id, request)| (id.clone(), request.clone()))
        .collect();
    p.offset = (p.offset + 8) % n.max(1);
    p.next = now + if p.unavailable { 6. } else { 1.8 };
    p.pending = direct::request(&s.login, Query::Overview { seen, check });
    tx.wake_at(p.next);
}

pub(super) fn receive(s: &mut Desktop, tx: &mut Tx, response: Outcome, seen: Vec<String>) {
    if !s.ctl.authorized() {
        return;
    }
    let p = &mut s.overview;
    p.pending = false;
    if let Ok(Reply::Overview(data)) = response {
        p.unavailable = false;
        p.unread = data.unread;
        p.uncertain.retain(|_, r| !data.confirmed.contains(r));
        // A result can already be on screen when the directory catches
        // up. Do not wait another full polling period to acknowledge it.
        if seen.len() == 16 || (seen.is_empty() && !acknowledgements(s).is_empty()) {
            s.overview.next = 0.;
        }
    } else {
        // Keep last-known markers if this service is offline or predates the feature.
        p.unavailable = true;
    }
    tx.request_poll();
}

#[derive(Default, Clone, Copy, Debug, PartialEq, Eq)]
pub(super) struct Flags {
    pub(super) unread: bool,
    active: bool,
    issue: Option<&'static str>,
}
impl Flags {
    fn merge(&mut self, other: Self) {
        self.active |= other.active;
        self.unread |= other.unread;
        self.issue = self.issue.or(other.issue);
    }
    fn has(self, bucket: Bucket) -> bool {
        match bucket {
            Bucket::Attention => self.issue.is_some(),
            Bucket::Unread => self.unread,
            Bucket::Active => self.active,
        }
    }
}

// Build once per view, before the tree prunes collapsed branches. A parent
// inherits each flag at most once, regardless of how deep a session sits.
#[derive(Default)]
pub(super) struct Summary<'a> {
    sessions: HashMap<&'a str, Flags>,
    parents: HashMap<(&'a str, &'a str), Flags>,
    counts: [usize; 3],
}
impl<'a> Summary<'a> {
    pub(super) fn new(s: &'a Desktop) -> Self {
        let mut summary = Self::default();
        for g in &s.groups {
            let host = agent_id(g);
            for t in &g.sessions {
                let flags = s.overview.flags(g, t);
                if flags == Flags::default() {
                    continue;
                }
                summary.sessions.insert(&t.id, flags);
                summary.parents.entry((host, "")).or_default().merge(flags);
                for b in [Bucket::Active, Bucket::Unread, Bucket::Attention] {
                    summary.counts[b as usize] += usize::from(flags.has(b));
                }
                if let Some(tree) = &g.outline {
                    for f in tree.ancestors(tree.parent(&t.id)) {
                        summary
                            .parents
                            .entry((host, &f.id))
                            .or_default()
                            .merge(flags);
                    }
                }
            }
        }
        summary
    }
    pub(super) fn session(&self, id: &str) -> Flags {
        self.sessions.get(id).copied().unwrap_or_default()
    }
    pub(super) fn host(&self, host: &str) -> Flags {
        self.folder(host, "")
    }
    pub(super) fn folder(&self, host: &str, id: &str) -> Flags {
        self.parents.get(&(host, id)).copied().unwrap_or_default()
    }
}

fn path(groups: &[Group], g: &Group, t: &Session) -> (String, String) {
    let mut parts = vec![agent_title(groups, g)];
    let mut keep = 1;
    if let Some(tree) = &g.outline {
        for f in tree.ancestors(tree.parent(&t.id)).into_iter().rev() {
            if f.project {
                keep = 2;
            }
            parts.push(f.name.clone());
        }
    }
    let full = parts.join(" / ");
    let compact = if parts.len() > keep + 1
        && rune::text::advance(&full, font(TYPE_NOTE, WEIGHT_NOTE)) > 268.
    {
        format!(
            "{} / … / {}",
            parts[..keep].join(" / "),
            parts.last().unwrap()
        )
    } else {
        full.clone()
    };
    (compact, full)
}
fn elapsed(at: i64) -> String {
    if at <= 0 {
        return "新回复".into();
    }
    let now = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .unwrap_or_default()
        .as_secs();
    let minutes = now.saturating_sub(at as u64) / 60;
    match minutes {
        0 => "刚刚".into(),
        1..60 => format!("{minutes} 分钟前"),
        60..1440 => format!("{} 小时前", minutes / 60),
        _ => format!("{} 天前", minutes / 1440),
    }
}

#[cfg(test)]
mod tests;
