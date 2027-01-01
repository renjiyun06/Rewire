//! Session-scoped timeline and its message projection. Neither view opens
//! executor files or uses a local thread identifier.
use crate::agent::{Event, Notify};
use crate::message_time::MessageTime;
use crate::wire::history::{History, Row, View};
use std::{
    sync::{Arc, Mutex, mpsc},
    thread,
    time::Duration,
};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Kind {
    Input,
    Commentary,
    Reply,
    Marker,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Entry {
    pub seq: u64,
    pub at: MessageTime,
    pub kind: Kind,
    pub text: String,
}

impl Entry {
    pub fn call_id(&self) -> Option<&str> {
        (self.kind == Kind::Input).then_some(())?;
        self.text
            .strip_prefix("Rewire call: ")
            .filter(|s| s.len() == 36 && uuid::Uuid::try_parse(s).is_ok())
    }
}

#[derive(Clone, Debug, PartialEq)]
pub enum Snapshot {
    Unavailable,
    Messages(Vec<Arc<Entry>>, Option<u64>, bool),
    Journal(Vec<Arc<Record>>, bool),
}
#[derive(Debug, Clone, PartialEq)]
pub struct Record {
    pub event: Arc<Row>,
    pub date: String,
    pub time: String,
}

impl std::ops::Deref for Record {
    type Target = Row;
    fn deref(&self) -> &Row {
        &self.event
    }
}

impl Record {
    pub fn new(event: Arc<Row>) -> Self {
        let stamp = chrono::DateTime::from_timestamp_millis(event.at)
            .map(|utc| utc.with_timezone(&chrono::Local));
        Self {
            event,
            date: stamp.map_or_else(String::new, |t| t.format("%Y/%m/%d").to_string()),
            time: stamp.map_or_else(String::new, |t| t.format("%H:%M:%S").to_string()),
        }
    }
}

fn snapshot(history: &History, view: View, delivered: u64) -> Snapshot {
    let rows = history.rows().iter().filter(|r| r.seq > delivered);
    match view {
        View::Activity => Snapshot::Messages(
            rows.map(|r| {
                Arc::new(Entry {
                    seq: r.seq,
                    at: MessageTime::from_seconds(r.at / 1000),
                    kind: match r.kind.as_str() {
                        "request" | "resume" => Kind::Input,
                        "note" => Kind::Commentary,
                        "final" => Kind::Reply,
                        _ => Kind::Marker,
                    },
                    text: r.text.clone(),
                })
            })
            .collect(),
            history.older(),
            history.pending(),
        ),
        View::Timeline => Snapshot::Journal(
            rows.map(|r| Arc::new(Record::new(r.clone()))).collect(),
            history.pending(),
        ),
    }
}

struct Target {
    generation: u64,
    session: String,
    before: u64,
    after: u64,
    view: View,
}

// A single background reader sleeps while the panel is closed. Replacing a
// selection or switching tabs retires the previous cursor and generation.
#[derive(Default)]
pub struct Watcher(Mutex<Option<mpsc::Sender<Option<Target>>>>);
impl Watcher {
    pub fn start(&self, notify: Notify, ctl: std::sync::Weak<crate::agent::Control>) {
        let (tx, rx) = mpsc::channel::<Option<Target>>();
        *self.0.lock().unwrap() = Some(tx);
        thread::spawn(move || {
            let mut next = rx.recv();
            while let Ok(mut request) = next {
                while let Ok(newer) = rx.try_recv() {
                    request = newer;
                }
                let Some(target) = request else {
                    next = rx.recv();
                    continue;
                };
                let mut history = if target.after > 0 {
                    History::after(target.session, target.view, target.after)
                } else {
                    History::new(target.session, target.view, target.before)
                };
                let mut delivered = target.after;
                let mut unavailable = false;
                loop {
                    let result = ctl
                        .upgrade()
                        .and_then(|c| c.media_client())
                        .and_then(|wire| history.poll(&wire).ok());
                    let delay = if let Some(changed) = result {
                        let full =
                            history.rows().iter().filter(|r| r.seq > delivered).count() == 60;
                        if changed || unavailable {
                            notify(Event::Transcript(
                                target.generation,
                                snapshot(&history, target.view, delivered),
                            ));
                            if let Some(row) = history.rows().last() {
                                delivered = row.seq;
                            }
                        }
                        unavailable = false;
                        if target.before > 0 {
                            next = rx.recv();
                            break;
                        } else if full {
                            Duration::ZERO
                        } else {
                            Duration::from_millis(650)
                        }
                    } else {
                        if !unavailable {
                            notify(Event::Transcript(target.generation, Snapshot::Unavailable));
                        }
                        unavailable = true;
                        Duration::from_secs(3)
                    };
                    match rx.recv_timeout(delay) {
                        Ok(change) => {
                            next = Ok(change);
                            break;
                        }
                        Err(mpsc::RecvTimeoutError::Timeout) => {}
                        Err(mpsc::RecvTimeoutError::Disconnected) => return,
                    }
                }
            }
        });
    }
    pub fn set(&self, generation: u64, session: &str, view: Option<View>, before: u64, after: u64) {
        if let Some(tx) = self.0.lock().unwrap().as_ref() {
            let _ = tx.send(view.map(|view| Target {
                generation,
                session: session.to_owned(),
                before,
                after,
                view,
            }));
        }
    }
}
