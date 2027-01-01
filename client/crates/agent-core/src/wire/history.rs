//! Both desktop views read the session journal. A cursor always refers to an
//! original event sequence, including when a projection omits intermediate events.
use super::Wire;
use anyhow::{Result, ensure};
use serde::Deserialize;
use serde_json::{Value, json};
use std::sync::Arc;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum View {
    Activity,
    Timeline,
}

#[derive(Default, Deserialize, Debug, PartialEq, Eq)]
#[serde(rename_all = "camelCase")]
pub struct Details {
    pub step: Option<u64>,
    pub duration_ms: Option<u64>,
}

#[derive(Deserialize, Debug, PartialEq, Eq)]
pub struct Row {
    pub seq: u64,
    pub at: i64,
    pub call: String,
    pub kind: String,
    pub status: String,
    pub text: String,
    // The message projection deliberately omits execution metadata.
    #[serde(default)]
    pub run: String,
    #[serde(default)]
    pub details: Details,
}

#[derive(Deserialize)]
struct Page {
    id: String,
    ok: bool,
    rows: Vec<Row>,
    pending: bool,
    projection: Option<String>,
    more: Option<bool>,
}

pub struct History {
    session: String,
    view: View,
    before: u64,
    resume: u64,
    initialized: bool,
    rows: Vec<Arc<Row>>,
    older: bool,
    pending: bool,
}

impl History {
    pub fn new(session: String, view: View, before: u64) -> Self {
        Self {
            session,
            view,
            before,
            resume: 0,
            initialized: false,
            rows: vec![],
            older: false,
            pending: false,
        }
    }

    /// Continue from the last row actually seen, including after reading older pages.
    pub fn after(session: String, view: View, cursor: u64) -> Self {
        let mut h = Self::new(session, view, 0);
        h.resume = cursor;
        h
    }

    fn request(&self) -> Value {
        let follow = self.before == 0 && (self.initialized || self.resume > 0);
        let after = if follow {
            self.rows.last().map_or(self.resume, |r| r.seq)
        } else {
            0
        };
        let mut body = json!({"id":self.session,"before":self.before,"after":after});
        if self.view == View::Activity {
            body["projection"] = json!("activity");
        }
        if follow && after == 0 {
            body["follow"] = json!(true);
        }
        body
    }

    pub fn poll(&mut self, wire: &Wire) -> Result<bool> {
        self.accept(serde_json::from_value(
            wire.op("journal-read", self.request())?,
        )?)
    }

    pub fn rows(&self) -> &[Arc<Row>] {
        &self.rows
    }
    pub fn pending(&self) -> bool {
        self.pending
    }
    pub fn older(&self) -> Option<u64> {
        self.rows.first().filter(|_| self.older).map(|r| r.seq)
    }

    // Reject a wrong session, view or page atomically. A retry starts at the
    // last confirmed row. An older relay may ignore a projection request.
    fn accept(&mut self, page: Page) -> Result<bool> {
        let activity = self.view == View::Activity;
        ensure!(page.ok && page.id == self.session && page.rows.len() <= 60);
        if activity {
            ensure!(page.projection.as_deref() == Some("activity") && page.more.is_some());
        } else {
            ensure!(page.projection.is_none());
        }
        let append = self.before == 0 && self.initialized;
        let mut tail = if append {
            self.rows.last().map_or(self.resume, |r| r.seq)
        } else {
            self.resume
        };
        for r in &page.rows {
            ensure!(r.seq > tail && r.seq <= 9_007_199_254_740_991);
            if self.before > 0 {
                ensure!(r.seq < self.before);
            }
            if activity {
                ensure!(matches!(
                    r.kind.as_str(),
                    "request"
                        | "resume"
                        | "note"
                        | "final"
                        | "paused"
                        | "context"
                        | "gap"
                        | "result"
                        | "lease"
                ));
                if r.kind == "request" {
                    ensure!(
                        r.call.len() == 36
                            && uuid::Uuid::try_parse(&r.call).is_ok()
                            && r.text == format!("Rewire call: {}", r.call)
                    );
                }
            } else {
                ensure!(tail == 0 || r.seq == tail + 1);
            }
            tail = r.seq;
        }
        if self.before > 0 {
            ensure!(!page.rows.is_empty() && (activity || tail + 1 == self.before));
        }
        if append && page.rows.is_empty() && self.pending == page.pending {
            return Ok(false);
        }
        if !append {
            self.rows.clear();
            self.older = if activity {
                page.more == Some(true)
            } else {
                page.rows.first().is_some_and(|r| r.seq > 1)
            };
        }
        self.pending = page.pending;
        self.rows.extend(page.rows.into_iter().map(Arc::new));
        if self.rows.len() > 160 {
            self.rows.drain(..self.rows.len() - 120);
            self.older = true;
        }
        self.initialized = true;
        Ok(true)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    fn page(kind: &str, seqs: &[u64]) -> Page {
        Page {
            id: "s".into(),
            ok: true,
            pending: false,
            projection: Some("activity".into()),
            more: Some(false),
            rows: seqs
                .iter()
                .map(|&seq| Row {
                    seq,
                    at: 1000,
                    call: "c".into(),
                    kind: kind.into(),
                    status: "done".into(),
                    text: "相同的可见消息".into(),
                    run: String::new(),
                    details: Details::default(),
                })
                .collect(),
        }
    }

    #[test]
    fn sparse_activity_keeps_the_source_cursor_and_retries_invalid_pages() {
        let mut h = History::new("s".into(), View::Activity, 0);
        assert_eq!(
            h.request(),
            json!({"id":"s","projection":"activity","after":0,"before":0})
        );
        let mut first = page("note", &[12, 577]);
        first.more = Some(true);
        assert!(h.accept(first).unwrap());
        assert_eq!(h.older(), Some(12));
        assert_eq!(h.request()["after"], 577);
        let mut other = page("note", &[580]);
        other.id = "wrong".into();
        assert!(h.accept(other).is_err());
        let mut raw = page("note", &[600]);
        raw.projection = None;
        assert!(h.accept(raw).is_err());
        for bad in [
            page("tool", &[578]),
            page("note", &[579, 579]),
            page("final", &[630, 612]),
            page("note", &[577]),
        ] {
            assert!(h.accept(bad).is_err());
        }
        assert_eq!(h.request()["after"], 577);
        assert_eq!(h.rows().len(), 2);
        assert!(h.accept(page("final", &[705])).unwrap());
        assert_eq!(h.rows().len(), 3);
        assert!(!h.accept(page("note", &[])).unwrap());
        let mut older = History::new("s".into(), View::Activity, 12);
        assert!(older.accept(page("note", &[7, 12])).is_err());
        assert!(older.accept(page("note", &[7, 10])).unwrap());
        assert_eq!(older.older(), None);
        assert_eq!(older.request()["before"], 12);
    }

    #[test]
    fn empty_open_transitions_to_forward_reads_without_skipping_a_burst() {
        let mut h = History::new("s".into(), View::Activity, 0);
        assert!(h.accept(page("note", &[])).unwrap());
        assert_eq!(h.request()["follow"], true);
        for n in 0..4 {
            let seqs = (1..=60).map(|i| (n * 60 + i) * 2).collect::<Vec<_>>();
            assert!(h.accept(page("note", &seqs)).unwrap());
            assert_eq!(h.request()["after"], seqs[59]);
        }
        assert!(h.older().is_some());
        assert!(h.rows().len() <= 160);
    }

    #[test]
    fn resume_keeps_the_cursor_even_after_an_empty_response() {
        let mut h = History::after("s".into(), View::Timeline, 60);
        assert_eq!(h.request()["after"], 60);
        let mut p = page("tool", &[]);
        p.projection = None;
        p.more = None;
        assert!(h.accept(p).unwrap());
        assert_eq!(h.request()["after"], 60);
        let mut wrong = page("tool", &[62]);
        wrong.projection = None;
        assert!(h.accept(wrong).is_err());
        let p = serde_json::from_value(json!({"id":"s","ok":true,"pending":false,"rows":[{
            "seq":61,"at":100,"call":"c","kind":"tool","run":"r","status":"done",
            "text":"调用工具","details":{"step":3,"durationMs":28}
        }]}))
        .unwrap();
        assert!(h.accept(p).unwrap());
        assert_eq!(h.rows()[0].details.duration_ms, Some(28));
        assert_eq!(h.rows()[0].details.step, Some(3));
        assert_eq!(h.request()["after"], 61);
    }

    #[test]
    fn full_timeline_still_requires_contiguous_rows() {
        let mut h = History::new("s".into(), View::Timeline, 0);
        let full = |seqs: &[u64]| Page {
            projection: None,
            more: None,
            ..page("tool", seqs)
        };
        assert!(h.accept(full(&[4, 5])).unwrap());
        assert!(h.accept(full(&[7])).is_err());
        assert_eq!(h.request()["after"], 5);
        assert!(h.accept(full(&[6, 7])).unwrap());
        assert_eq!(h.older(), Some(4));
    }
}
