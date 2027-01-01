//! Native OpenCode CLI. ACP controls the current prompt, while the result
//! belongs to the Rewire call in the image and only arrives via MCP.
mod acp;
use self::acp::Rpc;
use crate::{
    activity::{Report, Status},
    codex::{Suspension, heartbeat::Heartbeat},
    config::Config,
    execution::{Executor, Model, Settings},
    mcp::{Server, Servers},
    wire::{Lease, Revoked, Usage, Wire},
    worker::Notify,
};
use anyhow::{Context, Result, bail, ensure};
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

fn session_id(s: &str) -> Result<&str> {
    ensure!(
        s.starts_with("ses_")
            && (5..=128).contains(&s.len())
            && s.bytes()
                .all(|b| b.is_ascii_alphanumeric() || b"_-".contains(&b)),
        "OpenCode 会话编号无效"
    );
    Ok(s)
}
fn valid_model(id: &str) -> bool {
    id.len() <= 192
        && id
            .split_once('/')
            .is_some_and(|(provider, model)| !provider.is_empty() && !model.is_empty())
        && id
            .bytes()
            .all(|c| c.is_ascii_alphanumeric() || b"._-~/:".contains(&c))
}
fn option<'a>(reply: &'a Value, key: &str) -> Option<&'a Value> {
    reply["configOptions"]
        .as_array()?
        .iter()
        .find(|v| v["id"] == key)
}
fn values<'a>(reply: &'a Value, key: &str) -> impl Iterator<Item = &'a str> {
    option(reply, key)
        .and_then(|v| v["options"].as_array())
        .into_iter()
        .flatten()
        .filter_map(|v| v["value"].as_str())
}
fn set(
    rpc: &mut Rpc,
    id: &str,
    key: &str,
    value: &str,
    check: impl FnMut() -> Result<()>,
) -> Result<Value> {
    let reply = rpc.request(
        "session/set_config_option",
        json!({"sessionId":id,"configId":key,"value":value}),
        check,
    )?;
    ensure!(
        option(&reply, key).is_some_and(|v| v["currentValue"] == value),
        "OpenCode 未采用所选设置"
    );
    Ok(reply)
}
fn select(
    rpc: &mut Rpc,
    id: &str,
    settings: &Settings,
    mut check: impl FnMut() -> Result<()>,
) -> Result<()> {
    let mut reply = set(rpc, id, "model", &settings.model, &mut check)?;
    if let Some(v) = option(&reply, "effort") {
        ensure!(
            values(&reply, "effort").any(|v| v == settings.effort),
            "OpenCode 不支持所选思考强度"
        );
        if v["currentValue"] != settings.effort {
            reply = set(rpc, id, "effort", &settings.effort, check)?;
        }
    } else {
        ensure!(
            settings.effort == "default",
            "该 OpenCode 模型只支持默认强度"
        )
    }
    ensure!(
        option(&reply, "model").is_some_and(|m| m["currentValue"] == settings.model),
        "OpenCode 模型不匹配"
    );
    Ok(())
}
fn efforts(reply: &Value) -> Vec<String> {
    let mut entries = vec!["default".to_owned()];
    for v in values(reply, "effort") {
        if !v.is_empty()
            && v.len() <= 32
            && v.bytes()
                .all(|c| c.is_ascii_alphanumeric() || b"._-".contains(&c))
            && entries.len() < 24
            && !entries.iter().any(|s| s == v)
        {
            entries.push(v.into());
        }
    }
    entries
}
pub fn catalog(cwd: &Path, stop: &AtomicBool) -> Result<Vec<Model>> {
    // ACP lists the available variants only for the selected model. Use a
    // separate unprompted session, never switch models on a user's session.
    let start = Instant::now();
    let check = || {
        ensure!(!stop.load(Ordering::Acquire), "代理正在退出");
        ensure!(
            start.elapsed() < Duration::from_secs(9),
            "OpenCode 模型探测超时"
        );
        Ok(())
    };
    let mut rpc = Rpc::start(cwd, check)?;
    let reply = rpc.request("session/new", json!({"cwd":cwd,"mcpServers":[]}), check)?;
    let id = session_id(
        reply["sessionId"]
            .as_str()
            .context("OpenCode 未返回会话编号")?,
    )?;
    let mut models: Vec<_> = values(&reply, "model")
        .filter(|s| valid_model(s))
        .map(|s| Model {
            executor: Executor::OpenCode,
            id: s.into(),
            efforts: vec!["default".into()],
            fast: false,
        })
        .collect();
    models.sort_by(|a, b| a.id.cmp(&b.id));
    models.dedup_by(|a, b| a.id == b.id);
    // Bound optional variant discovery so a large catalogue cannot prevent
    // Codex/Pi registration. Always re-check the model at execution time.
    if models.len() <= 2048 {
        for model in &mut models {
            if start.elapsed() >= Duration::from_secs(6) {
                break;
            }
            if option(&reply, "model").is_some_and(|v| v["currentValue"] == model.id) {
                model.efforts = efforts(&reply);
            } else if let Ok(v) = set(&mut rpc, id, "model", &model.id, check) {
                model.efforts = efforts(&v);
            } else {
                break;
            }
        }
    }
    rpc.request("session/delete", json!({"sessionId":id}), check)?;
    ensure!(
        !models.is_empty() && models.len() <= 2048,
        "OpenCode 未返回可用的模型目录，请核对本机设置"
    );
    Ok(models)
}

fn servers(mcp: &Servers, url: &str) -> Vec<Value> {
    let mut result = vec![json!({"type":"http","name":"rewire","url":url,"headers":[]})];
    for (name, svc) in mcp.iter() {
        if !svc.environment_ready() || svc.cwd.is_some() {
            continue;
        }
        let pairs = |fields: &std::collections::BTreeMap<String, String>| {
            fields
                .iter()
                .filter_map(|(k, v)| Server::expand(v).map(|s| json!({"name":k,"value":s})))
                .collect::<Vec<_>>()
        };
        result.push(if let Some(url) = &svc.url {
            json!({"type":"http","name":name,"url":url,"headers":pairs(&svc.headers)})
        } else {
            json!({"name":name,"command":svc.command,"args":svc.args,"env":pairs(&svc.env)})
        });
    }
    result
}

struct Session {
    id: String,
    rpc: Rpc,
}
#[derive(Default)]
pub(crate) struct Pool(Mutex<HashMap<String, Session>>);
impl Pool {
    pub(crate) fn clear(&self) {
        let stale = std::mem::take(&mut *self.0.lock().unwrap());
        drop(stale)
    }
    pub(crate) fn forget(&self, lease: &Lease) {
        if let Some(key) = &lease.session_id {
            let stale = self.0.lock().unwrap().remove(key);
            drop(stale)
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
        let key = lease
            .session_id
            .as_deref()
            .filter(|k| !k.is_empty())
            .context("缺少 Rewire 会话编号")?;
        let prior = lease
            .call
            .thread
            .as_deref()
            .map(|s| {
                session_id(
                    s.strip_prefix("opencode:")
                        .context("非 OpenCode 上下文，请开启新上下文")?,
                )
            })
            .transpose()?;
        let mut hb = Heartbeat::new(wire, lease, stop, on_beat);
        let mut report = Report::start(lease, notify).context("缺少活动会话编号")?;
        let result = (|| {
            let mut check = || -> Result<()> {
                if hb.before_start()? {
                    return Err(Suspension::Held.into());
                }
                Ok(())
            };
            check()?;
            let cached = self.0.lock().unwrap().remove(key);
            let mut session = match cached.filter(|s| Some(s.id.as_str()) == prior && s.rpc.alive())
            {
                Some(s) => s,
                None => {
                    let mut rpc = Rpc::start(&cfg.workspace, &mut check)?;
                    let mut params =
                        json!({"cwd":cfg.workspace,"mcpServers":servers(&cfg.mcp,&wire.mcp_url())});
                    let id = if let Some(id) = prior {
                        params["sessionId"] = json!(id);
                        let r = rpc.request("session/resume", params, &mut check)?;
                        ensure!(
                            r.get("sessionId").is_none_or(|n| n == id),
                            "OpenCode 返回了其他会话"
                        );
                        id.to_owned()
                    } else {
                        let reply = rpc.request("session/new", params, &mut check)?;
                        session_id(
                            reply["sessionId"]
                                .as_str()
                                .context("OpenCode 未返回会话编号")?,
                        )?
                        .to_owned()
                    };
                    Session { id, rpc }
                }
            };
            select(&mut session.rpc, &session.id, &lease.execution, &mut check)?;
            check()?;
            let outcome = session.run(wire, lease, &mut hb, &mut report);
            if outcome.is_ok() || outcome.as_ref().is_err_and(|e| e.is::<Suspension>()) {
                // Limit idle processes. Evicted sessions resume from the local OpenCode store.
                let mut pool = self.0.lock().unwrap();
                if pool.len() < 4 {
                    pool.insert(key.to_owned(), session);
                }
            } else {
                let _ = session.rpc.cancel(&session.id);
            }
            outcome
        })();
        report.finish(match &result {
            Ok(_) => Status::Done,
            Err(e) if stop.load(Ordering::Acquire) || e.is::<Revoked>() || e.is::<Suspension>() => {
                Status::Stopped
            }
            _ => Status::Failed,
        });
        result.map(|usage| (String::new(), usage))
    }
}
impl Session {
    fn run(
        &mut self,
        wire: &Wire,
        lease: &Lease,
        hb: &mut Heartbeat<'_>,
        report: &mut Report,
    ) -> Result<Option<Usage>> {
        let thread = format!("opencode:{}", self.id);
        let turn = uuid::Uuid::new_v4().to_string();
        // Bind before prompting. A tool is allowed to return an object immediately.
        let pause = wire.checkpoint(lease, "started", json!({"thread":thread,"turn":turn}))?;
        hb.confirmed();
        if pause {
            return Err(Suspension::Interrupted { thread, turn }.into());
        }
        // Synthetic context gives the adapter instructions only to the agent.
        // The visible user input remains the object-v1 notification.
        const GUIDE: &str = "Read workspace AGENTS.md for this Rewire invocation. Use Rewire MCP to inspect the exact call, check prior effects on resume, and return the requested object once via return:. In Code Mode call await tools.rewire.rewire_eval({code: smalltalk}) inside execute. Never rely on a text reply alone.";
        let request = self.rpc.send(
            "session/prompt",
            json!({"sessionId":self.id,
            "prompt":[{"type":"text","text":lease.call.notification()},
                {"type":"text","text":GUIDE,"annotations":{"audience":["assistant"]}}]}),
        )?;
        let mut abort = None;
        let mut visible = String::new();
        let mut usage = None;
        let mut done = false;
        loop {
            if let Some(reply) = hb.poll(usage)? {
                if reply["pause"] == true && abort.is_none() && !done {
                    self.rpc.cancel(&self.id)?;
                    abort = Some(Instant::now() + Duration::from_secs(12));
                }
                if abort.is_none()
                    && let Some(after) = reply["activityAfter"].as_u64()
                {
                    report.forward(wire, lease, after as usize);
                }
            }
            if done && !hb.retrying() {
                if abort.is_some() {
                    return Err(Suspension::Interrupted { thread, turn }.into());
                }
                return Ok(usage);
            }
            ensure!(
                done || abort.is_none_or(|d| Instant::now() < d),
                "OpenCode 中断未确认，未自动重放"
            );
            report.tick();
            let Some(msg) = self.rpc.read(hb.wait_time(Duration::from_millis(120)))? else {
                continue;
            };
            if msg["method"] == "session/update" {
                if msg["params"]["sessionId"] != self.id {
                    continue;
                }
                let update = &msg["params"]["update"];
                if update["sessionUpdate"] == "visible" {
                    if visible.len() < 8192 {
                        visible.push_str(update["text"].as_str().unwrap_or_default());
                    }
                    continue;
                }
                if !visible.is_empty() && update["sessionUpdate"] == "tool_call" {
                    crate::journal::event("note", "done", &visible, 0, None);
                    visible.clear();
                }
                if update["sessionUpdate"] == "usage_update" {
                    if let Some((n, w)) = update["used"].as_u64().zip(update["size"].as_u64()) {
                        usage = Usage::new(n, w);
                    }
                } else {
                    report.acp(update)
                }
                continue;
            }
            ensure!(msg["id"] == request, "OpenCode 返回了其他请求的响应");
            ensure!(
                msg["error"].is_null(),
                "OpenCode 执行失败，请核对本机账号、工具权限和模型"
            );
            if !visible.is_empty() {
                crate::journal::event("final", "done", &visible, 0, None);
                visible.clear();
            }
            match msg["result"]["stopReason"].as_str() {
                Some("end_turn") => done = true,
                Some("cancelled") if abort.is_some() => done = true,
                _ => bail!("OpenCode 未正常完成本轮，未自动重放"),
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn opaque_ids_and_model_specific_effort() {
        assert!(session_id("ses_Ab-120").is_ok());
        for value in ["pi:old", "", "ses_", "ses_../other"] {
            assert!(session_id(value).is_err());
        }
        assert!(valid_model("openrouter/z-ai/glm-5.3:free"));
        for value in ["/model", "vendor/", "vendor", "a/b c"] {
            assert!(!valid_model(value));
        }
        let opts = json!({"configOptions":[{"id":"effort","options":[
            {"value":"default"},{"value":"low"},{"value":"low"},{"value":"not a variant"},{"value":"high"}]}]});
        assert_eq!(efforts(&opts), ["default", "low", "high"]);
        assert_eq!(efforts(&Value::Null), ["default"]);
        let model = Model {
            executor: Executor::OpenCode,
            id: "openrouter/test".into(),
            efforts: efforts(&opts),
            fast: false,
        };
        assert_eq!(
            serde_json::to_value(&model).unwrap()["executor"],
            "opencode"
        );
        let mut choice = Settings::default();
        choice.select(&model);
        assert!(model.permits(&choice));
        choice.executor = Executor::Pi;
        assert!(!model.permits(&choice));
    }
    #[test]
    fn inject_http_and_stdio_without_changing_the_original() {
        let mcp = Servers::parse(
            r#"{"mcpServers":{
            "docs":{"url":"https://example.invalid/mcp","headers":{"X-Test":"value"}},
            "stdio":{"command":"test command","args":["a b"],"env":{"FOO":"bar"}},
            "wrong-dir":{"command":"other","cwd":"/different"}
        }}"#,
        )
        .unwrap();
        let injected = servers(&mcp, "http://127.0.0.1:1234/mcp");
        assert_eq!(injected.len(), 3);
        assert_eq!(injected[0]["name"], "rewire");
        assert_eq!(
            injected[1]["headers"][0],
            json!({"name":"X-Test","value":"value"})
        );
        assert_eq!(injected[2]["args"][0], "a b");
        assert_eq!(injected[2]["env"][0], json!({"name":"FOO","value":"bar"}));
        assert_eq!(mcp.iter().count(), 3);
    }
}
