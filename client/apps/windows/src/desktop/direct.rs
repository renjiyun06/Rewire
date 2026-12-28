//! Account chats are a sibling of the node tree. All their state, including
//! pending writes, is discarded on logout and never sent to the node worker.
use super::*;
use crate::account::{
    Command,
    chats::{Error, Inbox, Line, Outcome, Query, Reply, Thread},
};
use std::cell::Cell;
mod ui;
pub(super) use ui::{body, dialog, header, member, section};
const SECTION: &str = "section:chats";

struct Draft {
    edit: TextEdit,
    sending: bool,
    retry: Option<(String, String)>,
    issue: Option<&'static str>,
}
impl Default for Draft {
    fn default() -> Self {
        Self {
            edit: TextEdit::new(""),
            sending: false,
            retry: None,
            issue: None,
        }
    }
}
struct Create {
    peer: String,
    subject: TextEdit,
    options: bool,
    highlight: usize,
    retry: Option<(String, String, String)>,
    sending: bool,
    issue: Option<&'static str>,
}
#[derive(Default)]
struct Feed {
    id: String,
    lines: Vec<Line>,
    fetching: bool,
    through: u64,
    far: bool,
    issue: Option<&'static str>,
}
impl Feed {
    fn first(&self) -> u64 {
        self.lines.first().map_or(0, |x| x.number)
    }
    fn last(&self) -> u64 {
        self.lines.last().map_or(0, |x| x.number)
    }
}

#[derive(Default)]
pub(super) struct State {
    inbox: Inbox,
    feed: Feed,
    drafts: HashMap<String, Draft>,
    dialog: Option<Create>,
    opening: Option<String>,
    next: f64,
    listing: bool,
    issue: Option<&'static str>,
    focused: Cell<bool>,
}
impl State {
    pub(super) fn current(&self) -> Option<&Thread> {
        self.inbox.threads.iter().find(|t| t.id == self.feed.id)
    }
    pub(super) fn creating(&self) -> bool {
        self.dialog.is_some()
    }
    pub(super) fn unread(&self) -> bool {
        self.inbox.threads.iter().any(|t| t.unread > 0)
    }
    pub(super) fn leave(&mut self) {
        self.feed = Feed::default();
        self.opening = None;
        self.dialog = None;
        self.hide();
    }
    pub(super) fn hide(&self) {
        self.focused.set(false);
    }
    fn refresh(&mut self, tx: &mut Tx) {
        self.next = 0.;
        tx.request_poll();
    }
    fn draft(&self) -> &Draft {
        &self.drafts[&self.feed.id]
    }
    fn ready(&self) -> bool {
        if !self.inbox.writable || self.current().is_none() {
            return false;
        }
        let draft = self.draft();
        !draft.sending
            && !draft.edit.text.trim().is_empty()
            && draft.edit.text.chars().count() <= 8000
    }
}

fn request(form: &login::Form, q: Query) -> bool {
    form.name().is_some()
        && form
            .sender
            .as_ref()
            .is_some_and(|tx| tx.send(Command::Chat(form.attempt, q)).is_ok())
}

pub(super) fn poll(s: &mut Desktop, now: f64, tx: &mut Tx) {
    if s.login.name().is_none() || s.ctl.closing() {
        return;
    }
    let d = &mut s.direct;
    if now >= d.next {
        d.next = now + if d.feed.id.is_empty() { 2.8 } else { 1.3 };
        tx.wake_at(d.next);
        if !d.listing {
            d.listing = request(
                &s.login,
                Query::List {
                    revision: d.inbox.revision.clone(),
                },
            );
            if !d.listing {
                d.issue = Some(Error::Network.message());
            }
        }
        mark_read(s);
    }
}

fn mark_read(s: &mut Desktop) {
    let d = &mut s.direct;
    if d.creating() || !d.focused.get() || d.feed.far || !d.current().is_some_and(|t| t.unread > 0)
    {
        return;
    }
    let through = d.feed.last();
    if through > d.feed.through
        && request(
            &s.login,
            Query::Read {
                id: d.feed.id.clone(),
                through,
            },
        )
    {
        d.feed.through = through;
    }
}

fn fetch(s: &mut Desktop, back: bool) {
    let d = &mut s.direct;
    let Some(row) = d.current() else { return };
    let count = row.count;
    let feed = &mut d.feed;
    if feed.fetching || (back && feed.first() <= 1) || (!back && feed.last() >= count) {
        return;
    }
    feed.fetching = request(
        &s.login,
        Query::History {
            id: feed.id.clone(),
            after: (!back && feed.last() > 0).then(|| feed.last()),
            before: back.then(|| feed.first()),
        },
    );
}

fn select(s: &mut Desktop, tx: &mut Tx, id: String) {
    if s.ctl.authorized() {
        s.navigate(Destination::Direct(id), tx)
    } else {
        open(s, tx, id)
    }
}
pub(super) fn open(s: &mut Desktop, tx: &mut Tx, id: String) {
    if !s.direct.inbox.threads.iter().any(|t| t.id == id) {
        return;
    }
    if s.ctl.authorized() {
        s.show_transcript(false);
        s.media.suspend();
        s.usage_open = false;
        s.archive.menu = None;
        s.folders.popup = None;
    }
    let d = &mut s.direct;
    if d.feed.id != id {
        d.feed = Feed {
            id: id.clone(),
            ..Default::default()
        };
        d.drafts.entry(id.clone()).or_default();
        d.hide();
    }
    d.refresh(tx);
    tx.focus(format!("dm-text-{id}"), false);
    tx.scroll_into_view(format!("dm-row-{id}"));
    fetch(s, false);
}
fn start_dialog(s: &mut Desktop, tx: &mut Tx) {
    if s.ctl.authorized() {
        s.navigate(Destination::StartDirect, tx);
    } else {
        start(s, tx)
    }
}
pub(super) fn start(s: &mut Desktop, tx: &mut Tx) {
    let d = &mut s.direct;
    let people = &d.inbox.contacts;
    if !d.inbox.writable || people.is_empty() || d.dialog.is_some() {
        return;
    }
    let single = people.len() == 1;
    d.dialog = Some(Create {
        peer: if single {
            people[0].clone()
        } else {
            String::new()
        },
        subject: TextEdit::new(""),
        options: false,
        highlight: 0,
        retry: None,
        sending: false,
        issue: None,
    });
    tx.focus(if single { "dm-subject" } else { "dm-peer" }, false);
}
fn cancel(s: &mut Desktop) {
    if let Some(form) = &mut s.direct.dialog
        && !form.sending
    {
        if form.options {
            form.options = false
        } else {
            s.direct.dialog = None
        }
    }
}
fn create(s: &mut Desktop, _tx: &mut Tx) {
    let d = &mut s.direct;
    let Some(form) = &mut d.dialog else { return };
    if form.sending || !d.inbox.writable || !d.inbox.contacts.contains(&form.peer) {
        return;
    }
    let subject = form.subject.text.trim().to_owned();
    if subject.chars().count() > 64 {
        form.issue = Some("主题最多 64 个字。");
        return;
    }
    let peer = form.peer.clone();
    let request_id = match &form.retry {
        Some((a, b, key)) if *a == peer && *b == subject => key.clone(),
        _ => uuid::Uuid::new_v4().to_string(),
    };
    form.retry = Some((peer.clone(), subject.clone(), request_id.clone()));
    form.options = false;
    form.issue = None;
    form.sending = request(
        &s.login,
        Query::Create {
            peer,
            subject,
            request: request_id,
        },
    );
    if !form.sending {
        form.issue = Some("暂时无法发起聊天，请重试。")
    }
}

fn send(s: &mut Desktop, id: &str) {
    let d = &mut s.direct;
    if d.feed.id != id || !d.ready() {
        return;
    }
    let draft = d.drafts.get_mut(id).unwrap();
    let text = draft.edit.text.clone();
    let key = match &draft.retry {
        Some((value, key)) if *value == text => key.clone(),
        _ => uuid::Uuid::new_v4().to_string(),
    };
    draft.retry = Some((text.clone(), key.clone()));
    draft.issue = None;
    draft.sending = request(
        &s.login,
        Query::Send {
            id: id.to_owned(),
            text,
            request: key,
        },
    );
    if !draft.sending {
        draft.issue = Some("消息未发送，草稿已保留。")
    }
}

pub(super) fn receive(s: &mut Desktop, tx: &mut Tx, attempt: u64, query: Query, response: Outcome) {
    if attempt != s.login.attempt || s.login.name().is_none() || s.ctl.closing() {
        return;
    }
    let d = &mut s.direct;
    match query {
        Query::List { .. } => {
            d.listing = false;
            d.issue = None;
            match response {
                Ok(Reply::Inbox(inbox)) => {
                    d.inbox = inbox;
                    if let Some(form) = &mut d.dialog {
                        form.highlight =
                            form.highlight.min(d.inbox.contacts.len().saturating_sub(1));
                        if !d.inbox.contacts.contains(&form.peer) {
                            form.peer.clear()
                        }
                    }
                    if !d.feed.id.is_empty() && d.current().is_none() {
                        d.feed = Default::default();
                        d.hide();
                    }
                    if let Some(id) = d.opening.take() {
                        if d.inbox.threads.iter().any(|t| t.id == id) {
                            s.folders.expand_section(SECTION);
                            select(s, tx, id);
                            return;
                        }
                    }
                }
                Err(e) => {
                    d.issue = Some(e.message());
                    return;
                }
                _ => (),
            }
            fetch(s, false);
            mark_read(s);
        }
        Query::History { id, after, before } => {
            if d.feed.id != id {
                return;
            }
            let feed = &mut d.feed;
            if before.is_some_and(|n| n != feed.first())
                || before.is_none() && after.unwrap_or(0) != feed.last()
            {
                return;
            }
            feed.fetching = false;
            feed.issue = None;
            match response {
                Ok(Reply::Messages(mut page)) => {
                    if let Some(old_first) = before {
                        if page
                            .messages
                            .last()
                            .is_some_and(|m| m.number + 1 == old_first)
                        {
                            page.messages.append(&mut feed.lines);
                            feed.lines = page.messages;
                            tx.scroll_into_view(format!("dm-line-{id}-{old_first}"));
                        }
                    } else {
                        let initial = feed.lines.is_empty();
                        let mine = page
                            .messages
                            .last()
                            .is_some_and(|line| Some(line.author.as_str()) == s.login.name());
                        feed.lines.extend(page.messages);
                        if initial || mine {
                            tx.scroll_to_bottom_instant(format!("dm-feed-{id}"));
                        }
                        if page.count > feed.last() {
                            d.refresh(tx);
                        }
                    }
                }
                Err(e) => feed.issue = Some(e.message()),
                _ => (),
            }
        }
        Query::Read { id, through } => {
            if response.is_err() && d.feed.id == id && d.feed.through == through {
                d.feed.through = 0;
            }
            if response.is_ok() {
                d.refresh(tx)
            }
        }
        Query::Create { request: key, .. } => {
            let Some(form) = &mut d.dialog else { return };
            if !form.retry.as_ref().is_some_and(|(_, _, k)| *k == key) {
                return;
            }
            form.sending = false;
            match response {
                Ok(Reply::Written(id)) => {
                    d.dialog = None;
                    d.opening = Some(id);
                    d.refresh(tx);
                }
                Err(Error::Network) => form.issue = Some("尚未确认创建结果，请重试。"),
                Err(e) => form.issue = Some(e.message()),
                _ => (),
            }
        }
        Query::Send {
            id,
            text,
            request: key,
        } => {
            let Some(draft) = d.drafts.get_mut(&id) else {
                return;
            };
            if !draft.retry.as_ref().is_some_and(|(_, k)| *k == key) {
                return;
            }
            draft.sending = false;
            match response {
                Ok(Reply::Written(ack)) if ack == id => {
                    if draft.edit.text == text {
                        draft.edit = TextEdit::new("")
                    }
                    draft.retry = None;
                    draft.issue = None;
                    d.refresh(tx);
                }
                Err(e) if e != Error::Network => draft.issue = Some(e.message()),
                _ => draft.issue = Some("尚未确认送达。保留原文再发送一次即可重试。"),
            }
        }
    }
}
#[cfg(test)]
mod tests;
