//! One outstanding read per viewer. The executor owns the live timeline.
//! Neither a slow viewer nor a failed delivery may block a turn or its heartbeats.
use super::{Kind, LIMIT, Status, Step, Timeline};
use crate::wire::{Lease, Page, Wire, locate};
use anyhow::{Result, ensure};
use serde::{Deserialize, Serialize};
use serde_json::json;
use std::{sync::mpsc, thread};

// Do not serialize Timeline, Step, the input event, or the local item ID.
#[derive(Serialize, Deserialize)]
struct Row(usize, Kind, Status, String, u64, Option<u64>);

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
struct Frame {
    after: usize,
    total: usize,
    elapsed: u64,
    rows: Vec<Row>,
}

impl Frame {
    fn project(t: &Timeline, after: usize) -> Self {
        let rows = t
            .steps
            .iter()
            .filter(|s| s.seq > after)
            .map(|s| {
                // Notes originate in free-form Codex commentary. Keep their position
                // and icon without sharing the text of the local activity panel.
                let title = if s.kind == Kind::Note {
                    "更新进度".into()
                } else {
                    s.title.clone()
                };
                Row(s.seq, s.kind, s.status, title, s.start_ms, s.duration_ms)
            })
            .collect();
        Self {
            after,
            total: t.total,
            elapsed: t.elapsed,
            rows,
        }
    }

    fn apply(self, t: &mut Timeline) -> Result<()> {
        // A second viewer may have joined and requested a longer suffix.
        ensure!(
            self.after <= cursor(t)
                && self.total >= t.total
                && self.total <= u32::MAX as usize
                && self.elapsed >= t.elapsed
                && self.rows.len() <= LIMIT,
            "活动序号无效"
        );
        let mut last = self.after;
        for Row(n, kind, status, title, start, duration) in &self.rows {
            ensure!(
                *n > last
                    && *n <= self.total
                    && *start <= self.elapsed
                    && (*status == Status::Running) == duration.is_none()
                    && !title.is_empty()
                    && title.chars().count() <= 100
                    && !title.chars().any(char::is_control)
                    && (*kind != Kind::Note || title == "更新进度"),
                "活动摘要无效"
            );
            last = *n;
        }
        ensure!(last == self.total, "活动不完整");
        t.steps.retain(|s| s.seq <= self.after);
        for Row(seq, kind, status, title, start_ms, duration_ms) in self.rows {
            if t.steps.len() == LIMIT {
                t.steps.pop_front();
            }
            t.steps.push_back(Step {
                seq,
                kind,
                status,
                title,
                start_ms,
                duration_ms,
                id: String::new(),
            });
        }
        t.total = self.total;
        t.elapsed = self.elapsed;
        Ok(())
    }
}

// Only the completed prefix is immutable. A still-running operation can
// finish after later operations, or change its display name on completion.
fn cursor(t: &Timeline) -> usize {
    t.steps
        .iter()
        .find(|s| s.status == Status::Running)
        .map_or(t.total, |s| s.seq - 1)
}

#[derive(Default)]
pub(super) struct Forwarder(Option<mpsc::SyncSender<Frame>>);
impl Forwarder {
    pub(super) fn offer(&mut self, wire: &Wire, lease: &Lease, t: &Timeline, after: usize) {
        if after > t.total || t.status != Status::Running {
            return;
        }
        if self.0.is_none() {
            let (tx, rx) = mpsc::sync_channel::<Frame>(1);
            let (link, call, token) = (wire.clone(), lease.call.id.clone(), lease.lease.clone());
            let worker = thread::Builder::new()
                .name("rewire-activity-send".into())
                .spawn(move || {
                    while let Ok(frame) = rx.recv() {
                        let _ = link.op(
                            "activity-send",
                            json!({"id":call,"lease":token,"frame":frame}),
                        );
                    }
                });
            if worker.is_err() {
                return;
            }
            self.0 = Some(tx);
        }
        if let Some(tx) = &self.0 {
            let _ = tx.try_send(Frame::project(t, after));
        }
    }
}

/// One lease, including a fresh stream ID after resuming the same call.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Watch {
    pub session: String,
    pub call: String,
    binding: String,
    stream: String,
}
impl Watch {
    pub fn for_page(page: &Page) -> Option<Self> {
        let view = page.view.as_ref()?;
        let stream = view.activity_stream.as_ref()?;
        let (g, _) = locate(&page.groups, &view.id)?;
        let control = view.control.as_ref()?;
        let call = control.current_call.as_ref()?;
        if g.local
            || !g.ready
            || !control.online
            || control.paused
            || call.state != "running"
            || view.binding.is_empty()
            || call.id.is_empty()
            || stream.is_empty()
        {
            return None;
        }
        Some(Self {
            session: view.id.clone(),
            call: call.id.clone(),
            binding: view.binding.clone(),
            stream: stream.clone(),
        })
    }

    pub fn read(&self, wire: &Wire, current: &mut Option<Timeline>) -> Result<()> {
        let after = current.as_ref().map_or(0, cursor);
        let mut reply = wire.op(
            "activity-watch",
            json!({
                "id":self.session, "binding":self.binding, "call":self.call,
                "stream":self.stream, "after":after,
            }),
        )?;
        ensure!(reply["stream"] == self.stream, "活动已结束");
        let frame: Frame = serde_json::from_value(reply["frame"].take())?;
        let t =
            current.get_or_insert_with(|| Timeline::new(self.session.clone(), self.call.clone()));
        frame.apply(t)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn model() -> Timeline {
        Timeline::new("s".into(), "c".into())
    }

    #[test]
    fn only_operation_summaries_cross_the_wire() {
        let mut t = model();
        for value in [
            json!({"id":"PRIVATE1","type":"commandExecution","command":"PRIVATE","aggregatedOutput":"PRIVATE","commandActions":[{"type":"read","path":"/PRIVATE/文件.txt"}]}),
            json!({"id":"PRIVATE2","type":"fileChange","changes":[{"path":"C:/PRIVATE/main.rs","diff":"PRIVATE"}]}),
            json!({"id":"PRIVATE3","type":"mcpToolCall","tool":"rewire_eval","arguments":{"data":"PRIVATE"},"result":{"content":"PRIVATE"}}),
            json!({"id":"PRIVATE4","type":"agentMessage","phase":"commentary","text":"PRIVATE"}),
            json!({"id":"PRIVATE5","type":"reasoning","summary":"PRIVATE"}),
        ] {
            assert!(t.observe(&value, true, 25));
        }
        let packet = serde_json::to_string(&Frame::project(&t, 0)).unwrap();
        assert!(!packet.contains("PRIVATE"));
        assert_eq!(t.steps[3].title, "PRIVATE");
        let mut target = model();
        serde_json::from_str::<Frame>(&packet)
            .unwrap()
            .apply(&mut target)
            .unwrap();
        assert_eq!(
            target
                .steps
                .iter()
                .map(|s| s.title.as_str())
                .collect::<Vec<_>>(),
            [
                "读取 文件.txt",
                "修改文件 main.rs",
                "调用工具 rewire_eval",
                "更新进度",
                "思考"
            ]
        );
        assert_eq!(cursor(&target), 5);
        assert!(Frame::project(&t, cursor(&target)).rows.is_empty());
    }

    #[test]
    fn catch_up_and_merge_out_of_order_completions_with_bounded_history() {
        let (mut t, mut remote) = (model(), model());
        let step = json!({"type":"commandExecution","id":"first"});
        t.observe(&step, false, 0);
        t.observe(&json!({"type":"webSearch","id":"second"}), true, 5);
        Frame::project(&t, 0).apply(&mut remote).unwrap();
        assert_eq!(cursor(&remote), 0);
        t.observe(
            &json!({"type":"commandExecution","id":"first","exitCode":1}),
            true,
            10,
        );
        Frame::project(&t, cursor(&remote))
            .apply(&mut remote)
            .unwrap();
        assert_eq!(remote.steps[0].status, Status::Failed);
        assert_eq!(cursor(&remote), 2);
        for i in 3..=620 {
            t.observe(&json!({"type":"plan","id":i.to_string()}), true, i + 10);
            let after = if i % 50 == 0 { 0 } else { cursor(&remote) };
            Frame::project(&t, after).apply(&mut remote).unwrap();
        }
        assert_eq!(remote.steps.len(), LIMIT);
        assert_eq!(remote.steps[0].seq, t.steps[0].seq);
        assert_eq!(remote.total, t.total);
        let mut invalid = Frame::project(&t, 0);
        invalid.rows[0].3 = "unsafe\ntext".into();
        assert!(invalid.apply(&mut remote).is_err());
        assert_eq!(remote.steps.len(), LIMIT);
        assert!(Frame::project(&t, 620).apply(&mut model()).is_err());
    }
}
