//! OpenRouter via the locally installed Pi RPC runtime.
//! We don't pass credentials, chat history or file paths to the relay.
pub(crate) mod launch;
mod rpc;

use crate::{
    activity::{Report, Status},
    codex::{Suspension, heartbeat::Heartbeat},
    config::Config,
    execution::{Executor, Model},
    wire::{Lease, Revoked, Usage, Wire},
    worker::Notify,
};
use anyhow::{Context, Result, bail, ensure};
use launch::Launch;
use rpc::Rpc;
use serde_json::{Value, json};
use std::{
    collections::HashMap,
    path::Path,
    sync::{
        Mutex,
        atomic::{AtomicBool, Ordering},
    },
    time::{Duration, Instant},
};

fn model(raw: &Value) -> Option<Model> {
    if raw["provider"] != "openrouter" || raw["type"].as_str().is_some_and(|t| t != "chat") {
        return None;
    }
    let id = raw["id"].as_str()?;
    if id.is_empty()
        || id.len() > 160
        || !id
            .bytes()
            .all(|c| c.is_ascii_alphanumeric() || b"._-~/:".contains(&c))
    {
        return None;
    }
    let levels = ["off", "minimal", "low", "medium", "high", "xhigh", "max"];
    let map = raw["thinkingLevelMap"].as_object();
    let efforts = levels
        .iter()
        .enumerate()
        .filter(|(n, level)| {
            if !raw["reasoning"].as_bool().unwrap_or(false) {
                return *n == 0;
            }
            // Pi treats an explicit null as disabled. Missing standard levels
            // inherit Pi's defaults, while xhigh and max must be advertised.
            match map.and_then(|m| m.get(**level)) {
                Some(value) => !value.is_null(),
                None => *n <= 4,
            }
        })
        .map(|(_, l)| l.to_string())
        .collect::<Vec<_>>();
    if efforts.is_empty() {
        return None;
    }
    Some(Model {
        executor: Executor::Pi,
        id: id.to_owned(),
        efforts,
        fast: false,
    })
}

pub fn catalog(work: &Path, stop: &AtomicBool) -> Result<Vec<Model>> {
    let launch = Launch::find().context("未找到 Pi")?;
    let mut rpc = Rpc::start(launch.child(work, None, None)?)?;
    let reply = rpc.request(json!({"type":"get_available_models"}), || {
        ensure!(!stop.load(Ordering::Acquire), "代理正在退出");
        Ok(())
    })?;
    let mut models: Vec<_> = reply["models"]
        .as_array()
        .context("Pi 模型目录无效")?
        .iter()
        .filter_map(model)
        .collect();
    models.sort_by(|a, b| a.id.cmp(&b.id));
    models.dedup_by(|a, b| a.id == b.id);
    ensure!(!models.is_empty(), "请为 Pi 配置 OpenRouter");
    ensure!(models.len() <= 2048, "Pi 模型目录过大");
    Ok(models)
}

struct Session {
    thread: String,
    rpc: Rpc,
}

/// An entry is checked out while running. The relay grants only one live lease
/// per session. No idle timeout. Never resurrect an older binding after a switch.
#[derive(Default)]
pub(crate) struct Pool(Mutex<HashMap<String, Session>>);
impl Pool {
    pub(crate) fn clear(&self) {
        let old = std::mem::take(&mut *self.0.lock().unwrap());
        drop(old);
    }
    pub(crate) fn forget(&self, lease: &Lease) {
        if let Some(k) = lease.session_id.as_ref() {
            let old = self.0.lock().unwrap().remove(k);
            drop(old);
        }
    }

    pub(crate) fn execute(
        &self,
        cfg: &Config,
        wire: &Wire,
        lease: &Lease,
        stop: &AtomicBool,
        notify: Notify,
        on_beat: &mut dyn FnMut(bool),
    ) -> Result<(String, Option<Usage>)> {
        let mut heartbeat = Heartbeat::new(wire, lease, stop, on_beat);
        if heartbeat.before_start()? {
            return Err(Suspension::Held.into());
        }
        let key = lease
            .session_id
            .as_ref()
            .filter(|k| !k.is_empty())
            .context("缺少 Rewire 会话编号")?;
        let prior = lease.call.thread.as_deref();
        let mut report = Report::start(lease, notify);
        let result = (|| {
            let cached = self.0.lock().unwrap().remove(key);
            let cached = cached.filter(|s| Some(s.thread.as_str()) == prior && s.rpc.alive());
            let mut check = || {
                if heartbeat.before_start()? {
                    return Err(Suspension::Held.into());
                }
                Ok(())
            };
            let mut session = match cached {
                Some(s) => s,
                None => {
                    let launch = Launch::find().context("未找到 Pi")?;
                    let id = prior
                        .map(|s| {
                            s.strip_prefix("pi:")
                                .context("非 Pi 上下文，请开启新上下文")
                        })
                        .transpose()?;
                    let mut rpc = Rpc::start(launch.child(&cfg.workspace, Some(&cfg.mcp), id)?)?;
                    let state = rpc
                        .request(json!({"type":"get_state"}), &mut check)
                        .context("无法打开 Pi 会话，请核对会话文件和启动配置")?;
                    let actual = state["sessionId"].as_str().context("Pi 未返回会话编号")?;
                    ensure!(
                        uuid::Uuid::parse_str(actual).is_ok_and(|v| v.to_string() == actual)
                            && id.is_none_or(|old| old == actual),
                        "Pi 会话编号不匹配，已停止恢复"
                    );
                    Session {
                        rpc,
                        thread: format!("pi:{actual}"),
                    }
                }
            };
            let settings = &lease.execution;
            session.rpc.request(
                json!({"type":"set_model","provider":"openrouter","modelId":settings.model}),
                &mut check,
            )?;
            session.rpc.request(
                json!({"type":"set_thinking_level","level":settings.effort}),
                &mut check,
            )?;
            let state = session
                .rpc
                .request(json!({"type":"get_state"}), &mut check)?;
            ensure!(
                state["model"]["provider"] == "openrouter"
                    && state["model"]["id"] == settings.model
                    && state["thinkingLevel"] == settings.effort
                    && state["sessionId"].as_str() == session.thread.strip_prefix("pi:")
                    && state["isStreaming"] == false
                    && state["isCompacting"] == false
                    && state["pendingMessageCount"] == 0,
                "Pi 会话、模型或思考强度不匹配，未开始执行"
            );
            check()?;
            let result = session.run(wire, lease, &mut heartbeat, &mut report);
            if result.is_ok() || result.as_ref().is_err_and(|e| e.is::<Suspension>()) {
                self.0.lock().unwrap().insert(key.clone(), session);
            }
            result
        })();
        if let Some(r) = report {
            r.finish(if result.is_ok() {
                Status::Done
            } else if stop.load(Ordering::Acquire)
                || result
                    .as_ref()
                    .is_err_and(|e| e.is::<Revoked>() || e.is::<Suspension>())
            {
                Status::Stopped
            } else {
                Status::Failed
            });
        }
        result.map(|usage| (String::new(), usage))
    }
}

impl Session {
    fn run(
        &mut self,
        wire: &Wire,
        lease: &Lease,
        hb: &mut Heartbeat<'_>,
        report: &mut Option<Report>,
    ) -> Result<Option<Usage>> {
        let turn = uuid::Uuid::new_v4().to_string();
        // Pi doesn't issue turn ids. Bind before prompting so even an immediate
        // MCP return observes a running lease. Always supply the exact call id,
        // including when resuming after an abort before the first assistant text.
        let pause = wire.checkpoint(lease, "started", json!({"thread":self.thread,"turn":turn}))?;
        hb.confirmed();
        if pause {
            return Err(Suspension::Interrupted {
                thread: self.thread.clone(),
                turn,
            }
            .into());
        }
        let result = self.prompt(lease, wire, hb, report);
        match result {
            Err(e) => {
                // A revoked lease is never retried. Drop this runtime even if
                // its abort stalls, before sending a terminal receipt.
                let _ = self.rpc.send(json!({"type":"abort"}));
                return Err(e);
            }
            Ok(true) => {
                return Err(Suspension::Interrupted {
                    thread: self.thread.clone(),
                    turn,
                }
                .into());
            }
            Ok(false) => {}
        }
        let stats = self.rpc.request(json!({"type":"get_session_stats"}), || {
            hb.before_start()?;
            Ok(())
        })?;
        let u = &stats["contextUsage"];
        Ok(u["tokens"]
            .as_u64()
            .zip(u["contextWindow"].as_u64())
            .and_then(|(n, w)| Usage::new(n, w)))
    }

    fn prompt(
        &mut self,
        lease: &Lease,
        wire: &Wire,
        hb: &mut Heartbeat<'_>,
        report: &mut Option<Report>,
    ) -> Result<bool> {
        let prompt = self
            .rpc
            .send(json!({"type":"prompt","message":lease.call.notification()}))?;
        let deadline = Instant::now() + Duration::from_secs(20);
        let mut accepted = false;
        let mut abort: Option<(String, Instant)> = None;
        let mut ack = false;
        let mut settled = None;
        let mut failed = false;
        loop {
            if let Some(reply) = hb.poll(None)? {
                if reply["pause"] == true && abort.is_none() && settled.is_none() {
                    abort = Some((
                        self.rpc.send(json!({"type":"abort"}))?,
                        Instant::now() + Duration::from_secs(12),
                    ));
                }
                if abort.is_none()
                    && let Some(after) = reply["activityAfter"].as_u64()
                    && let Some(r) = report
                {
                    r.forward(wire, lease, after as usize);
                }
            }
            if accepted
                && let Some(aborted) = settled
                && (abort.is_none() || ack)
                && !hb.retrying()
            {
                if aborted && abort.is_some() {
                    return Ok(true);
                }
                ensure!(
                    !failed && !aborted,
                    "Pi 未能完成本轮，请检查模型和 OpenRouter 配置"
                );
                return Ok(false);
            }
            ensure!(accepted || Instant::now() < deadline, "Pi 未确认接收请求");
            ensure!(
                abort
                    .as_ref()
                    .is_none_or(|(_, t)| (ack && settled.is_some()) || Instant::now() < *t),
                "Pi 未确认打断，请核对调用状态"
            );
            if let Some(r) = report {
                r.tick()
            }
            let Some(v) = self.rpc.read(hb.wait_time(Duration::from_millis(150)))? else {
                continue;
            };
            match v["type"].as_str() {
                Some("response") if v["id"] == prompt => {
                    ensure!(
                        v["success"] == true && v["data"]["disposition"] == "started",
                        "Pi 未启动本轮请求"
                    );
                    accepted = true;
                }
                Some("response") if abort.as_ref().is_some_and(|(id, _)| v["id"] == *id) => {
                    ensure!(v["success"] == true, "Pi 中断失败");
                    ack = true;
                }
                Some("response") => bail!("Pi 收到未知响应"),
                Some("message_end") => {
                    failed = v["stop"] == "error";
                    if let Some(text) = v["visible"].as_str().filter(|s| !s.is_empty()) {
                        crate::journal::event(
                            if v["stop"] == "stop" { "final" } else { "note" },
                            if failed { "failed" } else { "done" },
                            text,
                            0,
                            None,
                        );
                    }
                }
                Some("agent_settled") => settled = Some(v["aborted"] == true),
                Some("tool_execution_start" | "tool_execution_end") => {
                    if let Some(r) = report {
                        let name = v["toolName"]
                            .as_str()
                            .unwrap_or("")
                            .strip_prefix("mcp__rewire__")
                            .unwrap_or_else(|| v["toolName"].as_str().unwrap_or(""));
                        r.item(&json!({"type":"mcpToolCall","id":v["toolCallId"],"tool":name,"result":{"isError":v["isError"]==true}}),v["type"]=="tool_execution_end");
                    }
                }
                _ => {}
            }
        }
    }
}
pub(crate) fn prepare(
    cfg: &mut Config,
    wire: &Wire,
    stop: &AtomicBool,
    notify: &Notify,
) -> Result<Vec<Model>> {
    let models = catalog(&cfg.workspace, stop)?;
    let conflicts = launch::mcp(&cfg.workspace, &wire.mcp_url(), &cfg.mcp)?;
    for key in conflicts {
        cfg.mcp.remove(&key);
        notify(crate::worker::Event::Problem(format!(
            "Pi 工作区已有同名服务，已保留原配置并跳过 {key}"
        )));
    }
    Ok(models)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::execution::Settings;
    #[test]
    fn pi_models_and_legacy_settings() {
        let mut s = Settings::default();
        let old = json!({"model":s.model,"effort":"high","fast":false});
        assert_eq!(json!(s), old);
        assert_eq!(serde_json::from_value::<Settings>(old).unwrap(), s);
        let mut raw = json!({"provider":"openrouter","type":"chat","id":"~vendor/m:free","reasoning":true,
            "thinkingLevelMap":{"off":"off","minimal":null,"low":null,"medium":"medium","high":null,"xhigh":"xhigh"}});
        let m = model(&raw).unwrap();
        assert_eq!(m.efforts, ["off", "medium", "xhigh"]);
        s.fast = true;
        s.select(&m);
        assert!(m.permits(&s) && !s.fast);
        assert_eq!(json!(s)["executor"], "pi");
        s.executor = Executor::Codex;
        assert!(!m.permits(&s));
        raw["thinkingLevelMap"] = json!({"off":null});
        assert_eq!(
            model(&raw).unwrap().efforts,
            ["minimal", "low", "medium", "high"]
        );
        raw["reasoning"] = json!(false);
        assert_eq!(model(&raw).unwrap().efforts, ["off"]);
        for (field, value) in [
            ("id", "vendor/invalid id"),
            ("type", "image"),
            ("provider", "another"),
        ] {
            let mut bad = raw.clone();
            bad[field] = json!(value);
            assert!(model(&bad).is_none());
        }
    }
    #[test]
    fn local_mcp_preserves_existing_configuration() -> Result<()> {
        let dir = std::env::temp_dir().join(uuid::Uuid::new_v4().to_string());
        let url = "http://127.0.0.1:41000/mcp";
        launch::mcp(&dir, url, &Default::default())?;
        launch::mcp(&dir, url, &Default::default())?;
        let file = dir.join(".pi/mcp.json");
        let original = std::fs::read(&file)?;
        assert!(launch::mcp(&dir, "http://127.0.0.1:42000/mcp", &Default::default()).is_err());
        assert_eq!(std::fs::read(file)?, original);
        std::fs::remove_dir_all(dir)?;
        Ok(())
    }
}
