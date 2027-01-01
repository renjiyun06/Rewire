//! The live strip is bounded. Durable events are projected independently, before eviction.
pub mod remote;
use crate::{
    wire::Lease,
    worker::{Event, Notify},
};
use serde_json::Value;
use std::{
    collections::VecDeque,
    sync::Arc,
    time::{Duration, Instant},
};

pub const LIMIT: usize = 512;
#[derive(Clone, Copy, Debug, PartialEq, Eq, serde::Serialize, serde::Deserialize)]
#[serde(rename_all = "camelCase")]
pub enum Status {
    Running,
    Done,
    Failed,
    Stopped,
}
#[derive(Clone, Copy, Debug, PartialEq, Eq, serde::Serialize, serde::Deserialize)]
#[serde(rename_all = "camelCase")]
pub enum Kind {
    Note,
    Plan,
    Read,
    Search,
    Edit,
    Command,
    Tool,
    Think,
    Context,
}
#[derive(Clone, Debug)]
pub struct Step {
    pub seq: usize,
    id: String,
    pub kind: Kind,
    pub title: String,
    pub status: Status,
    pub start_ms: u64,
    pub duration_ms: Option<u64>,
}
impl Step {
    pub fn duration(&self, now: u64) -> u64 {
        self.duration_ms
            .unwrap_or_else(|| now.saturating_sub(self.start_ms))
    }
}
#[derive(Clone, Debug)]
pub struct Timeline {
    pub session: String,
    pub call: String,
    pub steps: VecDeque<Step>,
    pub total: usize,
    pub elapsed: u64,
    pub status: Status,
}

fn short(value: &str, limit: usize) -> String {
    let mut s = String::new();
    for (i, c) in value.chars().enumerate() {
        if i == limit {
            s.push('…');
            break;
        }
        if c.is_control() || c.is_whitespace() {
            if !s.ends_with(' ') {
                s.push(' ')
            }
        } else if !matches!(c,'\u{202a}'..='\u{202e}'|'\u{2066}'..='\u{2069}') {
            s.push(c)
        }
    }
    s.trim().to_owned()
}
fn file(v: &Value) -> String {
    short(
        v.as_str()
            .unwrap_or("")
            .rsplit(['/', '\\'])
            .next()
            .unwrap_or(""),
        64,
    )
}
fn named(action: &str, name: String) -> String {
    if name.is_empty() {
        action.into()
    } else {
        format!("{action} {name}")
    }
}
fn describe(item: &Value, completed: bool) -> Option<(Kind, String)> {
    use Kind::*;
    let (kind, title) = match item["type"].as_str()? {
        "agentMessage" if completed && item["phase"] == "commentary" => {
            (Note, short(item["text"].as_str()?, 160))
        }
        "reasoning" => (Think, "思考".into()),
        "plan" => (Plan, "更新计划".into()),
        "contextCompaction" => (Context, "整理上下文".into()),
        "webSearch" => (Search, "搜索网页".into()),
        "imageView" => (Read, named("查看图片", file(&item["path"]))),
        "fileChange" => {
            let files = item["changes"].as_array()?;
            let label = files.first().map(|f| file(&f["path"])).unwrap_or_default();
            (
                Edit,
                if files.len() > 1 {
                    format!("修改 {} 个文件", files.len())
                } else {
                    named("修改文件", label)
                },
            )
        }
        "mcpToolCall" | "dynamicToolCall" => {
            let tool = item["tool"]
                .as_str()
                .filter(|t| {
                    t.len() <= 80
                        && t.chars()
                            .all(|c| c.is_ascii_alphanumeric() || "_./-".contains(c))
                })
                .unwrap_or("");
            (Tool, named("调用工具", tool.to_owned()))
        }
        "commandExecution" => {
            // Use structured labels only. Never retain command lines, searches, arguments or output.
            let action = &item["commandActions"][0];
            match action["type"].as_str() {
                Some("read") => {
                    let mut name = file(&action["name"]);
                    if name.is_empty() {
                        name = file(&action["path"])
                    }
                    (Read, named("读取", name))
                }
                Some("listFiles") => (Read, "查看文件列表".into()),
                Some("search") => (Search, "搜索本地文件".into()),
                _ => (Command, "执行命令".into()),
            }
        }
        _ => return None,
    };
    (!title.is_empty()).then_some((kind, title))
}
fn terminal(item: &Value) -> Status {
    match item["status"].as_str() {
        Some("interrupted" | "cancelled" | "canceled" | "aborted") => Status::Stopped,
        Some("failed" | "declined" | "error" | "denied") => Status::Failed,
        _ if item["exitCode"].as_i64().is_some_and(|x| x != 0)
            || !item["error"].is_null()
            || item["result"]["isError"] == true
            || item["success"] == false =>
        {
            Status::Failed
        }
        _ => Status::Done,
    }
}
impl Timeline {
    pub fn new(session: String, call: String) -> Self {
        Self {
            session,
            call,
            steps: VecDeque::new(),
            total: 0,
            elapsed: 0,
            status: Status::Running,
        }
    }
    pub fn observe(&mut self, item: &Value, completed: bool, ms: u64) -> bool {
        if self.status != Status::Running {
            return false;
        }
        let Some(id) = item["id"]
            .as_str()
            .filter(|s| !s.is_empty() && s.len() <= 256)
        else {
            return false;
        };
        let Some((kind, title)) = describe(item, completed) else {
            return false;
        };
        let duration_ms = completed.then(|| item["durationMs"].as_u64()).flatten();
        let status = if completed {
            terminal(item)
        } else {
            Status::Running
        };
        let step = if let Some(s) = self.steps.iter_mut().rev().find(|x| x.id == id) {
            if s.status != Status::Running || !completed {
                return false;
            }
            s
        } else {
            if self.steps.len() == LIMIT {
                let old = self
                    .steps
                    .iter()
                    .position(|s| s.status != Status::Running)
                    .unwrap_or(0);
                self.steps.remove(old);
            }
            self.total += 1;
            self.steps.push_back(Step {
                seq: self.total,
                id: id.into(),
                kind,
                title: String::new(),
                status,
                start_ms: ms.saturating_sub(duration_ms.unwrap_or(0)),
                duration_ms: None,
            });
            self.steps.back_mut().unwrap()
        };
        step.kind = kind;
        step.title = title;
        step.status = status;
        if completed {
            step.duration_ms =
                Some(duration_ms.unwrap_or_else(|| ms.saturating_sub(step.start_ms)));
        }
        self.elapsed = ms;
        true
    }
    pub fn end(&mut self, status: Status, ms: u64) {
        self.status = status;
        self.elapsed = ms;
        for s in &mut self.steps {
            if s.status == Status::Running {
                s.status = if status == Status::Failed {
                    Status::Failed
                } else {
                    Status::Stopped
                };
                s.duration_ms = Some(ms.saturating_sub(s.start_ms));
            }
        }
    }
}

fn journal_step(s: &Step, title: &str) {
    let kind = match s.kind {
        Kind::Read => "read",
        Kind::Search => "search",
        Kind::Edit => "edit",
        Kind::Command => "command",
        Kind::Tool => "tool",
        Kind::Think => "think",
        Kind::Context => "context",
        Kind::Plan => "plan",
        Kind::Note => "note",
    };
    let status = match s.status {
        Status::Running => "running",
        Status::Done => "done",
        Status::Stopped => "stopped",
        Status::Failed => "failed",
    };
    crate::journal::event(kind, status, title, s.seq, s.duration_ms);
}
pub struct Report {
    state: Timeline,
    start: Instant,
    last: Instant,
    dirty: bool,
    notify: Notify,
    forwarder: remote::Forwarder,
}
impl Report {
    pub fn start(lease: &Lease, notify: Notify) -> Option<Self> {
        let session = lease.session_id.as_ref().filter(|id| !id.is_empty())?;
        let start = Instant::now();
        let r = Self {
            state: Timeline::new(session.clone(), lease.call.id.clone()),
            start,
            last: start,
            dirty: false,
            notify,
            forwarder: Default::default(),
        };
        r.publish();
        Some(r)
    }
    fn publish(&self) {
        (self.notify)(Event::Progress(Arc::new(self.state.clone())))
    }
    pub fn forward(&mut self, wire: &crate::wire::Wire, lease: &Lease, after: usize) {
        self.state.elapsed = self.start.elapsed().as_millis() as u64;
        self.forwarder.offer(wire, lease, &self.state, after);
    }
    pub fn item(&mut self, item: &Value, completed: bool) {
        if self
            .state
            .observe(item, completed, self.start.elapsed().as_millis() as u64)
        {
            self.dirty = true;
            if let Some(s) = self.state.steps.iter().rev().find(|s| item["id"] == s.id) {
                let text = if s.kind == Kind::Note {
                    item["text"].as_str().unwrap_or(&s.title)
                } else {
                    &s.title
                };
                journal_step(s, text);
            }
        }
    }
    pub fn plan(&mut self, params: &Value) {
        // Only counts, not the model's plan text.
        let Some(rows) = params["plan"].as_array().filter(|v| !v.is_empty()) else {
            return;
        };
        let done = rows.iter().filter(|s| s["status"] == "completed").count();
        let item =
            serde_json::json!({"id":format!("plan-update:{}",self.state.total),"type":"plan"});
        self.dirty |= self
            .state
            .observe(&item, true, self.start.elapsed().as_millis() as u64);
        if let Some(s) = self.state.steps.back_mut()
            && s.kind == Kind::Plan
        {
            s.title = format!("更新计划 · 已完成 {done}/{} 步", rows.len());
            journal_step(s, &s.title);
        }
    }
    // ACP status deltas need not repeat the original operation. Only retain
    // the display label, never raw input/output, shell commands or free text.
    pub(crate) fn acp(&mut self, update: &Value) {
        match update["sessionUpdate"].as_str() {
            Some("plan") => return self.plan(update),
            Some("compaction_update") => {
                let completed = matches!(update["status"].as_str(), Some("completed" | "failed"));
                return self.item(&serde_json::json!({"id":update["compactionId"],"type":"contextCompaction","status":update["status"]}),completed);
            }
            Some("tool_call") => {}
            _ => return,
        }
        let Some(id) = update["toolCallId"]
            .as_str()
            .filter(|s| !s.is_empty() && s.len() <= 250)
        else {
            return;
        };
        let id = format!("acp:{id}");
        let previous = self.state.steps.iter().rev().find(|s| s.id == id);
        let path = file(&update["path"]);
        let (kind, title) = match update["kind"].as_str() {
            Some("read") => (Kind::Read, named("读取", path)),
            Some("search" | "fetch") => (Kind::Search, "搜索".into()),
            Some("edit" | "delete" | "move") => (Kind::Edit, named("修改文件", path)),
            Some("execute") => (Kind::Command, "执行命令".into()),
            Some("think") => (Kind::Think, "思考".into()),
            _ => {
                let name = update["name"]
                    .as_str()
                    .filter(|name| {
                        name.len() <= 80
                            && name
                                .bytes()
                                .all(|c| c.is_ascii_alphanumeric() || b"._-".contains(&c))
                    })
                    .unwrap_or("");
                let label = if name == "rewire_rewire_eval" {
                    "rewire_eval"
                } else {
                    name
                };
                (Kind::Tool, named("调用工具", label.into()))
            }
        };
        let completed = matches!(
            update["status"].as_str(),
            Some("completed" | "failed" | "cancelled")
        );
        let (kind, title) = if let Some(prev) = previous
            && update["kind"].is_null()
            && update["name"].is_null()
        {
            (prev.kind, prev.title.clone())
        } else {
            (kind, title)
        };
        if self
            .state
            .steps
            .iter()
            .any(|s| s.id == id && s.status != Status::Running)
        {
            return;
        }
        let changed = self.state.observe(
            &serde_json::json!({"id":id,"type":"mcpToolCall","status":update["status"]}),
            completed,
            self.start.elapsed().as_millis() as u64,
        );
        if let Some(step) = self.state.steps.iter_mut().rev().find(|s| s.id == id) {
            step.kind = kind;
            step.title = title;
            if changed {
                journal_step(step, &step.title);
            }
            self.dirty = true;
        }
    }
    pub fn tick(&mut self) {
        let interval = if self.dirty {
            Duration::from_millis(100)
        } else {
            Duration::from_secs(1)
        };
        if self.last.elapsed() >= interval {
            self.state.elapsed = self.start.elapsed().as_millis() as u64;
            self.publish();
            self.last = Instant::now();
            self.dirty = false;
        }
    }
    pub fn finish(mut self, status: Status) {
        let pending: Vec<_> = self
            .state
            .steps
            .iter()
            .enumerate()
            .filter_map(|(i, s)| (s.status == Status::Running).then_some(i))
            .collect();
        self.state
            .end(status, self.start.elapsed().as_millis() as u64);
        for index in pending {
            let step = &self.state.steps[index];
            journal_step(step, &step.title);
        }
        self.publish()
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;
    #[test]
    fn activity_deduplicates_and_ends_incomplete_steps() {
        let mut t = Timeline::new("a".into(), "x".into());
        let mut a = json!({"type":"commandExecution","id":"1","command":"PRIVATE","aggregatedOutput":"PRIVATE"});
        assert!(t.observe(&a, false, 20));
        assert!(!t.observe(&a, false, 30));
        a["exitCode"] = json!(1);
        assert!(t.observe(&a, true, 90));
        assert!(!t.observe(&a, true, 100));
        assert_eq!(t.steps[0].status, Status::Failed);
        assert_eq!(t.steps[0].duration(151), 70);
        assert!(!t.observe(
            &json!({"type":"agentMessage","phase":"final_answer","text":"PRIVATE","id":"fin"}),
            true,
            101
        ));
        assert!(t.observe(
            &json!({"type":"reasoning","summary":"PRIVATE","id":"m"}),
            false,
            110
        ));
        assert!(t.observe(&json!({"type":"fileChange","id":"p","changes":[{"path":r"C:\PRIVATE\main.rs","diff":"PRIVATE"}]}),false,130));
        assert!(t.observe(&json!({"type":"mcpToolCall","id":"tool","tool":"rewire_eval","arguments":{"key":"PRIVATE"},"result":{"isError":true}}),true,140));
        t.end(Status::Stopped, 160);
        assert_eq!(t.total, 4);
        assert_eq!(t.steps[1].status, Status::Stopped);
        assert_eq!(t.steps[2].title, "修改文件 main.rs");
        assert_eq!(t.steps[3].status, Status::Failed);
        assert!(!format!("{t:?}").contains("PRIVATE"));
        assert!(!t.observe(&a, true, 200));
    }
    #[test]
    fn activity_bounds_history_and_keeps_in_flight() {
        let mut t = Timeline::new("s".into(), "x".into());
        let item = json!({"type":"webSearch","id":"first","query":"PRIVATE"});
        t.observe(&item, false, 0);
        for i in 0..600 {
            t.observe(&json!({"type":"plan","id":i.to_string()}), true, i);
        }
        t.observe(&item, true, 800);
        assert_eq!(
            (t.total, t.steps.len(), t.steps[0].duration(999)),
            (601, LIMIT, 800)
        );
        assert_eq!(t.steps[0].title, "搜索网页");
    }
}
