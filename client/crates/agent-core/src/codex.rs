//! The Codex adapter speaks newline-delimited JSON over private stdio.
//! It never launches tools directly. The agent owns every process tree.
use crate::{
    config::{Config, VERSION},
    execution::Model,
    process::Child,
    wire::{Lease, Wire},
};
use anyhow::{Context, Result, bail, ensure};
use serde_json::{Value, json};
use std::{
    path::Path,
    sync::{
        atomic::{AtomicBool, Ordering},
        mpsc,
    },
    time::{Duration, Instant},
};

#[path = "codex/connection.rs"]
mod connection;
pub(crate) mod heartbeat;
pub use connection::Client;
use connection::{Server, Subscription};
pub(crate) use heartbeat::GRACE as HEARTBEAT_GRACE;
use heartbeat::Heartbeat;

pub fn probe(exe: &Path, work: &Path, stopping: &AtomicBool) -> Result<()> {
    let mut child = Child::launch(exe, &["login", "status"], work)?;
    child.input.take();
    let deadline = Instant::now() + Duration::from_secs(8);
    loop {
        if let Some(code) = child.wait(120)? {
            child.shutdown(0)?;
            ensure!(code == 0, "请在本机登录 Codex");
            return Ok(());
        }
        ensure!(!stopping.load(Ordering::Acquire), "正在退出");
        ensure!(Instant::now() < deadline, "Codex 登录检查超时");
    }
}

/// Owned by the agent worker, not an HTTP registration or a single lease.
/// Re-registration (including a rename) reuses a healthy local App Server.
#[derive(Default)]
pub struct Harness {
    server: Option<Server>,
}
impl Harness {
    pub fn connect(
        &mut self,
        exe: &Path,
        cwd: &Path,
        stop: &AtomicBool,
    ) -> Result<(Client, Vec<Model>)> {
        let deadline = Instant::now() + Duration::from_secs(11);
        let mut check = || {
            ensure!(!stop.load(Ordering::Acquire), "正在退出");
            ensure!(Instant::now() < deadline, "读取 Codex 模型列表超时");
            Ok(())
        };
        if self
            .server
            .as_ref()
            .is_some_and(|s| !s.client.alive() || !matches!(s.child.wait(0), Ok(None)))
        {
            // Reap the old Job before spawning a replacement. New requests
            // cannot use an old generation's pending RPCs or loaded set.
            self.server.take();
        }
        if self.server.is_none() {
            check()?;
            let server = Server::launch(exe, cwd)?;
            server.client.initialize(&mut check)?;
            self.server = Some(server);
        }
        let client = self.server.as_ref().unwrap().client.clone();
        let models = client.catalog(&mut check)?;
        Ok((client, models))
    }
}

impl Client {
    fn initialize(&self, check: &mut impl FnMut() -> Result<()>) -> Result<()> {
        self.rpc(
            "initialize",
            json!({"clientInfo":{"name":"rewire","title":"Rewire Agent","version":VERSION},
            "capabilities":{"experimentalApi":true}}),
            check,
        )?;
        self.send(json!({"method":"initialized"}))
    }

    fn catalog(&self, check: &mut impl FnMut() -> Result<()>) -> Result<Vec<Model>> {
        let mut models = Vec::<Model>::new();
        let mut cursor = Value::Null;
        for _ in 0..8 {
            let page = self.rpc(
                "model/list",
                json!({"limit":100, "cursor":cursor,"includeHidden":false}),
                check,
            )?;
            for item in page["data"].as_array().context("模型列表格式错误")? {
                if let Some(m) = Model::parse(item)
                    && !models.iter().any(|other| other.id == m.id)
                {
                    models.push(m);
                }
            }
            cursor = page["nextCursor"].clone();
            if cursor.is_null() {
                ensure!(
                    (1..=128).contains(&models.len()),
                    "Codex 未提供可用的模型列表"
                );
                return Ok(models);
            }
        }
        bail!("Codex 模型列表分页异常")
    }
    fn session(
        &self,
        wire: &Wire,
        cfg: &Config,
        lease: &Lease,
        check: &mut impl FnMut() -> Result<()>,
    ) -> Result<Subscription> {
        let call = &lease.call;
        let existing = call.thread.clone().map(|id| self.reserve(id)).transpose()?;
        let existing = match existing {
            Some(s) if s.loaded => return Ok(s),
            other => other,
        };
        let settings = &lease.execution;
        let mut opts = settings.thread(&cfg.workspace);
        // Rewire instructions belong in the visible workspace AGENTS.md.
        opts["config"]["mcp_servers"] = json!({"rewire":{"url":wire.mcp_url(),"required":true,
                "enabled_tools":["rewire_eval"],"tools":{"rewire_eval":{"approval_mode":"approve"}},
                "startup_timeout_sec":20,"tool_timeout_sec":60}});
        let method = if let Some(id) = &call.thread {
            opts["threadId"] = json!(id);
            opts["excludeTurns"] = json!(true);
            "thread/resume"
        } else {
            "thread/start"
        };
        let reply = self.rpc(method, opts, check)?;
        settings.check_reply(&reply)?;
        let thread = field(&reply["thread"], "id")?;
        ensure!(
            call.thread.as_ref().is_none_or(|prev| *prev == thread),
            "恢复的线程不匹配"
        );
        let sub = match existing {
            Some(s) => s,
            None => self.reserve(thread)?,
        };
        sub.mark_loaded()?;
        Ok(sub)
    }
}

fn field(v: &Value, key: &str) -> Result<String> {
    Ok(v[key]
        .as_str()
        .filter(|s| !s.is_empty())
        .context("App Server 响应字段缺失")?
        .to_string())
}
// Only report a suspension after a matching turn/completed. A pre-start hold
// never sent input and must not manufacture a continuation for a fresh call.
#[derive(Debug)]
pub enum Suspension {
    Held,
    Interrupted { thread: String, turn: String },
}
impl std::fmt::Display for Suspension {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "会话已暂停")
    }
}
impl std::error::Error for Suspension {}
impl Suspension {
    pub fn acknowledge(&self, wire: &Wire, lease: &Lease) -> Result<()> {
        match self {
            Self::Held => wire.report(lease, "held", json!({})),
            Self::Interrupted { thread, turn } => {
                wire.report(lease, "paused", json!({"thread":thread,"turn":turn}))
            }
        }
    }
}
#[derive(Default)]
struct Turn {
    progress: Option<crate::activity::Report>,
    thread: Option<String>,
    turn: Option<String>,
    final_text: Option<String>,
    finished: Option<String>,
    usage: Option<crate::wire::Usage>,
}
impl Turn {
    fn observe(&mut self, msg: &Value) {
        let p = &msg["params"];
        if self.thread.is_none() || p["threadId"].as_str() != self.thread.as_deref() {
            return;
        }
        if self.finished.is_none()
            && self.turn.is_some()
            && p["turnId"].as_str() == self.turn.as_deref()
            && let Some(r) = &mut self.progress
        {
            match msg["method"].as_str() {
                Some("turn/plan/updated") => r.plan(p),
                Some("item/started") => r.item(&p["item"], false),
                Some("item/completed") => r.item(&p["item"], true),
                _ => {}
            }
        }
        match msg["method"].as_str() {
            Some("thread/tokenUsage/updated")
                if self.finished.is_none()
                    && self.turn.is_some()
                    && p["turnId"].as_str() == self.turn.as_deref() =>
            {
                let info = &p["tokenUsage"];
                if let (Some(used), Some(window)) = (
                    info["last"]["totalTokens"].as_u64(),
                    info["modelContextWindow"].as_u64(),
                ) && let Some(usage) = crate::wire::Usage::new(used, window)
                {
                    self.usage = Some(usage);
                }
            }
            Some("item/completed")
                if self.turn.is_some()
                    && p["turnId"].as_str() == self.turn.as_deref()
                    && p["item"]["type"] == "agentMessage" =>
            {
                if let Some(t) = p["item"]["text"].as_str().filter(|t| !t.is_empty()) {
                    if p["item"]["phase"] == "final_answer" {
                        self.final_text = Some(t.to_owned());
                    }
                }
            }
            Some("turn/completed")
                if self.turn.is_some() && p["turn"]["id"].as_str() == self.turn.as_deref() =>
            {
                self.finished = Some(p["turn"]["status"].as_str().unwrap_or("invalid").to_owned())
            }
            _ => {}
        }
    }
    fn run(
        &mut self,
        client: &Client,
        cfg: &Config,
        wire: &Wire,
        lease: &Lease,
        heartbeat: &mut Heartbeat<'_>,
    ) -> Result<String> {
        let call = &lease.call;
        let pause = std::cell::Cell::new(false);
        let mut check = || -> Result<()> {
            if heartbeat.before_start()? {
                pause.set(true);
            }
            Ok(())
        };
        let sub = client.session(wire, cfg, lease, &mut check)?;
        check()?;
        if pause.get() {
            return Err(Suspension::Held.into());
        }
        let input = if lease.resume {
            "继续".to_string()
        } else {
            call.notification()
        };
        let thread = &sub.thread;
        self.thread = Some(thread.clone());
        // Once turn/start is in flight, a pause must wait for the corresponding
        // turn ID and interrupt it, never acknowledge a pre-start hold.
        let data = client.rpc(
            "turn/start",
            lease.execution.turn(thread, &input),
            &mut check,
        )?;
        let mut pause = pause.get();
        let turn = field(&data["turn"], "id")?;
        self.turn = Some(turn.clone());
        // Notifications can precede the response. Drain the dedicated queue
        // only after checking the authoritative turn ID, including fast replies.
        let result = (|| -> Result<()> {
            pause |= wire.checkpoint(lease, "started", json!({"thread":thread,"turn":turn}))?;
            heartbeat.confirmed();
            let mut interrupt_sent = None;
            let mut update = None;
            // A completed Codex turn can arrive during backoff. Keep the original
            // lease until it recovers before sending the single final receipt.
            while self.finished.is_none() || heartbeat.retrying() {
                let mut requested = None;
                if let Some(reply) = heartbeat.poll(update)? {
                    update = None;
                    pause |= reply["pause"] == true;
                    requested = reply["activityAfter"].as_u64().map(|n| n as usize);
                }
                if self.finished.is_some() {
                    if heartbeat.retrying() {
                        std::thread::sleep(heartbeat.wait_time(Duration::from_millis(100)));
                    }
                    continue;
                }
                if pause && interrupt_sent.is_none() {
                    sub.cancel();
                    interrupt_sent = Some(Instant::now());
                }
                ensure!(
                    !interrupt_sent.is_some_and(|t| t.elapsed() > Duration::from_secs(12)),
                    "执行器未确认打断，请核对调用状态"
                );
                if let Some(r) = &mut self.progress {
                    r.tick();
                    if let Some(after) = requested
                        && !pause
                    {
                        r.forward(wire, lease, after);
                    }
                }
                match sub
                    .events
                    .recv_timeout(heartbeat.wait_time(Duration::from_millis(150)))
                {
                    Ok(msg) => {
                        let previous = self.usage;
                        self.observe(&msg);
                        if previous != self.usage {
                            update = self.usage
                        }
                    }
                    Err(mpsc::RecvTimeoutError::Timeout) => continue,
                    Err(_) => bail!("Codex 会话已断开或事件队列已满"),
                }
            }
            Ok(())
        })();
        if let Err(err) = result {
            sub.cancel();
            let deadline = Instant::now() + Duration::from_secs(2);
            while let Ok(msg) = sub
                .events
                .recv_timeout(deadline.saturating_duration_since(Instant::now()))
            {
                if msg["method"] == "turn/completed" && msg["params"]["turn"]["id"] == turn {
                    break;
                }
                if Instant::now() >= deadline {
                    break;
                }
            }
            return Err(err);
        }
        if pause && self.finished.as_deref() == Some("interrupted") {
            return Err(Suspension::Interrupted {
                thread: thread.clone(),
                turn,
            }
            .into());
        }
        ensure!(
            self.finished.as_deref() == Some("completed"),
            "本轮 Codex 未完成"
        );
        // A turn can successfully return an object without producing a local message.
        Ok(self.final_text.take().unwrap_or_default())
    }
}

pub fn execute(
    cfg: &Config,
    wire: &Wire,
    lease: &Lease,
    client: &Client,
    stop: &AtomicBool,
    notify: crate::worker::Notify,
) -> Result<(String, Option<crate::wire::Usage>)> {
    execute_monitored(cfg, wire, lease, client, stop, notify, |_| {})
}

pub(crate) fn execute_monitored(
    cfg: &Config,
    wire: &Wire,
    lease: &Lease,
    client: &Client,
    stop: &AtomicBool,
    notify: crate::worker::Notify,
    mut on_beat: impl FnMut(bool),
) -> Result<(String, Option<crate::wire::Usage>)> {
    let mut heartbeat = Heartbeat::new(wire, lease, stop, &mut on_beat);
    if heartbeat.before_start()? {
        return Err(Suspension::Held.into());
    }
    ensure!(!stop.load(Ordering::Acquire), "代理正在退出");
    let mut run = Turn {
        progress: crate::activity::Report::start(lease, notify),
        ..Turn::default()
    };
    let result = run.run(client, cfg, wire, lease, &mut heartbeat);
    if let Some(r) = run.progress.take() {
        use crate::activity::Status;
        let outcome = if run.finished.as_deref() == Some("interrupted")
            || stop.load(Ordering::Acquire)
            || result
                .as_ref()
                .is_err_and(|e| e.is::<crate::wire::Revoked>() || e.is::<Suspension>())
        {
            Status::Stopped
        } else if result.is_ok() {
            Status::Done
        } else {
            Status::Failed
        };
        r.finish(outcome);
    }
    result.map(|text| (text, run.usage))
}

#[cfg(test)]
mod tests {
    use super::*;
    #[cfg(windows)]
    #[test]
    #[ignore = "requires installed Codex, does not run a model turn"]
    fn installed_codex_handshake() -> Result<()> {
        let (exe, cwd) = crate::config::test_executable()?;
        eprintln!("Installed CLI {} | cwd {}", exe.display(), cwd.display());
        probe(&exe, &cwd, &AtomicBool::new(false))?;
        let mut harness = Harness::default();
        let (client, models) = harness.connect(&exe, &cwd, &AtomicBool::new(false))?;
        eprintln!("discovered {} models", models.len());
        let pid = harness.server.as_ref().unwrap().child.id();
        let mut ids = Vec::new();
        for fast in [false, true] {
            let s = crate::execution::Settings {
                fast,
                ..Default::default()
            };
            if s.validate(&models).is_ok() {
                let mut opts = s.thread(&cwd);
                opts["ephemeral"] = json!(true);
                let reply = client.rpc("thread/start", opts, &mut || Ok(()))?;
                s.check_reply(&reply)?;
                ids.push(field(&reply["thread"], "id")?);
                eprintln!("confirmed ephemeral settings: {s:?}");
            }
        }
        let loaded = client.rpc("thread/loaded/list", json!({}), &mut || Ok(()))?;
        assert!(!ids.is_empty());
        for id in ids {
            assert!(loaded["data"].as_array().unwrap().iter().any(|v| v == &id));
        }
        harness.connect(&exe, &cwd, &AtomicBool::new(false))?;
        let server = harness.server.as_mut().unwrap();
        assert_eq!(pid, server.child.id());
        server.close()?;
        eprintln!(
            "real Codex app-server PID {pid}, exit {:?}",
            server.child.wait(1000)?
        );
        assert!(server.child.wait(0)?.is_some());
        Ok(())
    }
    #[test]
    fn reports_usage_only_for_the_current_thread_and_turn() {
        let mut task = Turn {
            thread: Some("a".into()),
            turn: Some("b".into()),
            ..Turn::default()
        };
        for (thread, turn, window) in [
            ("x", "b", 500),
            ("a", "x", 500),
            ("a", "b", 0),
            ("a", "b", 500),
        ] {
            let ev = json!({"method":"thread/tokenUsage/updated","params":{
                "threadId":thread,"turnId":turn,"tokenUsage":{"last":{"totalTokens":51},"total":{"totalTokens":531},"modelContextWindow":window}
            }});
            task.observe(&ev);
            assert_eq!(
                task.usage,
                if thread == "a" && turn == "b" {
                    crate::wire::Usage::new(51, window)
                } else {
                    None
                }
            );
        }
    }
    #[test]
    fn only_matching_final_text() {
        let mut server = Turn::default();
        server.thread = Some("test-thread".into());
        server.turn = Some("test-turn".into());
        for (turn, text, phase) in [
            ("test-turn", "过程", "commentary"),
            ("test-turn", "答复", "final_answer"),
            ("other", "其他", "final_answer"),
        ] {
            server.observe(&json!({"method":"item/completed","params":{"threadId":"test-thread","turnId":turn,"item":{"type":"agentMessage","phase":phase,"text":text}}}));
        }
        assert_eq!(server.final_text.as_deref(), Some("答复"));
    }
}
