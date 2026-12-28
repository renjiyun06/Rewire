//! Track this desktop's outgoing request IDs, even when the panel switches
//! conversations or closes to the tray. Never resend a message from here.
use crate::host_label::agent_title;
use rewire_core::wire::{Page, Target, Wire, locate};
use std::{
    collections::{HashMap, VecDeque},
    sync::{Condvar, Mutex},
    time::{Duration, Instant},
};

// Let the visible conversation's normal two-second refresh win. Other
// conversations use the same revision protocol, only while awaiting a reply.
const INTERVAL: Duration = Duration::from_millis(2200);
const RETRY: Duration = Duration::from_secs(5);

#[derive(Debug, PartialEq)]
pub(crate) struct Reply {
    pub session: String,
    pub request: String,
    pub host: String,
    pub name: String,
}

struct Request {
    // A lost send acknowledgement can still be confirmed by a later read.
    // Stop looking for rejected sends, but never time out a known queued turn.
    confirm_by: Option<Instant>,
    retry_of: Option<String>,
}

struct Pending {
    requests: HashMap<String, Request>,
    revision: String,
    due: Instant,
}

#[derive(Default)]
struct Queue {
    sessions: HashMap<String, Pending>,
    ready: VecDeque<Reply>,
    delivered: VecDeque<String>,
    stopped: bool,
}

#[derive(Default)]
pub(crate) struct Replies {
    queue: Mutex<Queue>,
    changed: Condvar,
}

impl Replies {
    pub fn track(&self, id: &str, request: &str, retry_of: Option<String>) {
        let mut q = self.queue.lock().unwrap();
        if id.is_empty()
            || request.is_empty()
            || q.stopped
            || q.delivered.iter().any(|r| r == request)
        {
            return;
        }
        let due = Instant::now() + INTERVAL;
        let p = q.sessions.entry(id.into()).or_insert_with(|| Pending {
            requests: HashMap::new(),
            revision: String::new(),
            due,
        });
        p.requests.entry(request.into()).or_insert(Request {
            confirm_by: Some(Instant::now() + Duration::from_secs(120)),
            retry_of,
        });
        p.revision.clear();
        p.due = p.due.min(due);
        self.changed.notify_one();
    }

    pub fn observe(&self, page: &Page) {
        let Some(view) = &page.view else { return };
        let mut q = self.queue.lock().unwrap();
        let Queue {
            sessions,
            ready,
            delivered,
            ..
        } = &mut *q;
        let Some(watch) = sessions.get_mut(&view.id) else {
            return;
        };
        let Some((group, row)) = locate(&page.groups, &view.id) else {
            return;
        };
        if view.turns.is_none() && watch.revision != view.revision {
            return;
        }
        let now = Instant::now();
        watch.revision.clone_from(&view.revision);
        watch.due = now + INTERVAL;
        for turn in view.turns.as_deref().unwrap_or_default() {
            let Some(key) = &turn.request else { continue };
            let Some(request) = watch.requests.get_mut(key) else {
                continue;
            };
            if request.retry_of.as_deref() == Some(turn.id.as_str()) {
                continue;
            }
            request.confirm_by = None;
            if !matches!(turn.state.as_str(), "completed" | "failed" | "cancelled") {
                continue;
            }
            watch.requests.remove(key);
            if turn.state == "completed" && !turn.answer.trim().is_empty() {
                ready.push_back(Reply {
                    session: view.id.clone(),
                    request: key.clone(),
                    host: agent_title(&page.groups, group),
                    name: row.name.clone(),
                });
                delivered.push_back(key.clone());
                if delivered.len() > 256 {
                    delivered.pop_front();
                }
            }
        }
        watch
            .requests
            .retain(|_, r| r.confirm_by.is_none_or(|until| until > now));
        if watch.requests.is_empty() {
            sessions.remove(&view.id);
        }
        self.changed.notify_one();
    }

    pub fn forget(&self) {
        let mut q = self.queue.lock().unwrap();
        q.sessions.clear();
        q.ready.clear();
        self.changed.notify_one();
    }

    pub fn stop(&self) {
        self.queue.lock().unwrap().stopped = true;
        self.changed.notify_one();
    }

    // No lock is held across a network call, OS notification, or connection
    // lookup. A notification failure must not stop chat or lease heartbeats.
    pub fn run(&self, connection: impl Fn() -> Option<Wire>, post: impl Fn(Reply)) {
        loop {
            let mut q = self.queue.lock().unwrap();
            let (id, revision) = loop {
                if q.stopped {
                    return;
                }
                if let Some(reply) = q.ready.pop_front() {
                    drop(q);
                    post(reply);
                    q = self.queue.lock().unwrap();
                    continue;
                }
                let Some((id, p)) = q.sessions.iter_mut().min_by_key(|(_, p)| p.due) else {
                    q = self.changed.wait(q).unwrap();
                    continue;
                };
                let now = Instant::now();
                if p.due <= now {
                    p.due = now + RETRY;
                    break (id.clone(), p.revision.clone());
                }
                let delay = p.due - now;
                q = self.changed.wait_timeout(q, delay).unwrap().0;
            };
            drop(q);
            let Some(wire) = connection() else { continue };
            if let Ok(page) = wire.page(Target::Session(&id), &revision, None, None, |_| {})
                && connection().is_some_and(|w| w.instance == wire.instance)
            {
                self.observe(&page);
            }
        }
    }
}

#[cfg(windows)]
pub(crate) fn register(workspace: &std::path::Path) -> bool {
    let mut app = rune_notify::Identity::new("Rewire.Agent", "Rewire Agent");
    if let Some(dir) = workspace.parent() {
        let icon = dir.join("reply-notification.png");
        let data = include_bytes!("../../../assets/rewire.png");
        use std::io::Write;
        if std::fs::File::create_new(&icon)
            .and_then(|mut f| f.write_all(data))
            .is_ok()
            || icon
                .symlink_metadata()
                .is_ok_and(|m| m.is_file() && m.len() == data.len() as u64)
        {
            app = app.icon(icon);
        }
    }
    rune_notify::register(&app).is_ok()
}

#[cfg(windows)]
fn notification(reply: Reply) -> rune_notify::Notification {
    // Windows already displays the registered app name above the toast text.
    let title = format!("{} ·「{}」有新回复", reply.host, reply.name);
    rune_notify::Notification::new(reply.request, title).info("session", reply.session)
}

#[cfg(windows)]
pub(crate) fn show(reply: Reply) {
    let _ = rune_notify::post(&notification(reply));
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::{Value, json};

    fn page(id: &str, turns: Value) -> Page {
        serde_json::from_value(json!({
            "groups":[{"agent":"A","local":false,"ready":true,"sessions":[
                {"id":id,"name":"开发","main":true,"pending":true}
            ]}],
            "view":{"id":id,"binding":"x","revision":"r","pending":true,"stored":true,"turns":turns}
        }))
        .unwrap()
    }

    fn turn(req: &str, state: &str, answer: &str) -> Value {
        json!({"id":"turn","request":req,"question":"private","state":state,"answer":answer})
    }

    #[test]
    fn only_this_desktops_submissions_alert_once_even_before_the_lease_ends() {
        let replies = Replies::default();
        let first = page(
            "a",
            json!([
                turn("old", "completed", "old answer"),
                turn("one", "completed", "private reply"),
                turn("two", "running", "progress"),
            ]),
        );
        replies.observe(&first);
        assert!(replies.queue.lock().unwrap().ready.is_empty());
        replies.track("a", "one", None);
        replies.track("a", "two", None);
        replies.observe(&page(
            "b",
            json!([turn("two", "completed", "other session")]),
        ));
        replies.observe(&first);
        replies.observe(&first);
        replies.observe(&page("a", Value::Null));
        assert_eq!(replies.queue.lock().unwrap().ready.len(), 1);
        replies.track("a", "one", None);
        replies.observe(&page(
            "a",
            json!([
                turn("one", "completed", "private reply"),
                turn("two", "completed", "next"),
            ]),
        ));
        let q = replies.queue.lock().unwrap();
        assert!(q.sessions.is_empty());
        assert_eq!(
            q.ready,
            ["one", "two"].map(|request| Reply {
                host: "A".into(),
                name: "开发".into(),
                session: "a".into(),
                request: request.into(),
            })
        );
    }

    #[test]
    fn same_named_sessions_include_their_own_host_in_one_notification_text() {
        let mut remote = page("remote-a", json!([turn("r1", "completed", "private")]));
        let mut local = page("local-b", json!([turn("r2", "completed", "private")]));
        remote.groups[0].agent = "工作站".into();
        remote.groups[0].sessions[0].name = "main".into();
        local.groups[0].agent = "办公电脑".into();
        local.groups[0].local = true;
        local.groups[0].sessions[0].name = "main".into();
        local.groups.push(remote.groups[0].clone());
        remote.groups = local.groups.clone();

        let replies = Replies::default();
        replies.track("local-b", "r2", None);
        replies.track("remote-a", "r1", None);
        replies.observe(&remote);
        replies.observe(&local);
        let mut q = replies.queue.lock().unwrap();
        assert_eq!(
            notification(q.ready.pop_front().unwrap()),
            rune_notify::Notification::new("r1", "工作站 ·「main」有新回复")
                .info("session", "remote-a")
        );
        assert_eq!(
            notification(q.ready.pop_front().unwrap()),
            rune_notify::Notification::new("r2", "办公电脑 ·「main」有新回复")
                .info("session", "local-b")
        );
    }

    #[test]
    fn duplicate_host_names_use_the_directorys_local_marker_and_distinct_suffixes() {
        let mut pages = ["here", "node_aaaa0001", "node_bbbb0001"]
            .map(|id| page(id, json!([turn(id, "completed", "reply")])));
        pages[0].groups[0].local = true;
        let groups: Vec<_> = pages.iter().map(|p| p.groups[0].clone()).collect();
        let replies = Replies::default();
        for p in &mut pages {
            p.groups.clone_from(&groups);
            let id = &p.view.as_ref().unwrap().id;
            replies.track(id, id, None);
            replies.observe(p);
        }
        let q = replies.queue.lock().unwrap();
        assert_eq!(
            q.ready.iter().map(|r| r.host.as_str()).collect::<Vec<_>>(),
            ["A · 本机", "A · a0001", "A · b0001"]
        );
    }

    #[test]
    fn failures_cancellations_and_empty_answers_finish_silently() {
        let r = Replies::default();
        for key in ["a", "b", "c"] {
            r.track("s", key, None);
        }
        r.observe(&page(
            "s",
            json!([
                turn("a", "failed", "diagnostic"),
                turn("b", "cancelled", "cancelled"),
                turn("c", "completed", "   "),
            ]),
        ));
        let q = r.queue.lock().unwrap();
        assert!(q.sessions.is_empty() && q.ready.is_empty());
    }

    #[test]
    fn successful_voice_retry_replaces_the_previous_turn() {
        let r = Replies::default();
        r.track("s", "voice", Some("turn".into()));
        r.observe(&page("s", json!([turn("voice", "failed", "retry")])));
        let mut new = turn("voice", "completed", "reply");
        new["id"] = json!("new");
        r.observe(&page("s", json!([new])));
        assert_eq!(r.queue.lock().unwrap().ready.len(), 1);
    }

    #[test]
    fn lost_receipt_is_reconciled_and_missing_submissions_stop_polling() {
        let r = Replies::default();
        for key in ["missing", "queued"] {
            r.track("s", key, None);
        }
        r.observe(&page("s", json!([turn("queued", "queued", "")])));
        {
            let mut q = r.queue.lock().unwrap();
            let pending = q.sessions.get_mut("s").unwrap();
            assert!(pending.requests["queued"].confirm_by.is_none());
            pending.requests.get_mut("missing").unwrap().confirm_by = Some(Instant::now());
        }
        r.observe(&page("s", Value::Null));
        assert_eq!(r.queue.lock().unwrap().sessions["s"].requests.len(), 1);
        r.observe(&page("s", json!([turn("queued", "completed", "reply")])));
        assert_eq!(r.queue.lock().unwrap().ready.len(), 1);
        r.stop();
        r.run(
            || panic!("read after shutdown"),
            |_| panic!("posted after shutdown"),
        );
    }
}
