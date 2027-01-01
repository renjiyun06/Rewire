//! Registration, leases and executor lifetimes are identical in both applications.
//! The caller supplies local executable discovery and consumes status changes.
use crate::{
    codex,
    config::Config,
    execution::{Executor, Model},
    opencode, pi,
    wire::{Revoked, Wire},
};
use anyhow::{Context, Result};
use serde_json::json;
use std::{
    collections::HashSet,
    path::PathBuf,
    sync::{
        Arc, Mutex,
        atomic::{AtomicBool, Ordering},
    },
    thread,
    time::{Duration, Instant},
};
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum State {
    Connecting,
    Reconnecting,
    Ready,
    Busy,
    Offline,
    Setup,
    Stopping,
}
pub enum Event {
    Progress(Arc<crate::activity::Timeline>),
    Status(State, String),
    Problem(String),
    Refresh,
    Connection(Option<Wire>),
    #[cfg(windows)]
    Guide(crate::guide::Change),
}
pub type Notify = Arc<dyn Fn(Event) + Send + Sync>;
// Serialize status changes only. No HTTP or process waits under this lock.
#[derive(Default)]
struct Activity {
    ready: bool,
    active: usize,
    executors: String,
    recovering: HashSet<String>,
    confirmed: Option<Instant>,
}
impl Activity {
    fn heartbeat(&mut self, id: &str, success: bool, notify: &Notify) {
        let changed = if success {
            self.confirmed = Some(Instant::now());
            self.recovering.remove(id)
        } else {
            self.recovering.insert(id.to_owned())
        };
        if changed {
            self.publish(notify);
        }
    }

    fn publish(&self, notify: &Notify) {
        if self.ready {
            if !self.recovering.is_empty() {
                notify(Event::Status(
                    State::Reconnecting,
                    "正在重连，已保留当前任务".into(),
                ))
            } else if self.active == 0 {
                notify(Event::Status(
                    State::Ready,
                    format!("{} 已就绪", self.executors),
                ))
            } else {
                notify(Event::Status(
                    State::Busy,
                    format!("{} 个会话正在执行", self.active),
                ))
            }
        }
    }
}

pub struct Worker {
    stop: AtomicBool,
    config: Mutex<Config>,
    pi: pi::Pool,
    open_code: opencode::Pool,
}
impl Worker {
    pub fn new(cfg: Config) -> Self {
        Self {
            stop: false.into(),
            config: Mutex::new(cfg),
            pi: pi::Pool::default(),
            open_code: opencode::Pool::default(),
        }
    }
    pub fn config(&self) -> Config {
        self.config.lock().unwrap().clone()
    }
    pub fn update(&self, cfg: Config) {
        *self.config.lock().unwrap() = cfg;
    }
    pub fn closing(&self) -> bool {
        self.stop.load(Ordering::Acquire)
    }
    pub fn request_stop(&self) -> bool {
        !self.stop.swap(true, Ordering::AcqRel)
    }
    fn changed(&self, cfg: &Config) -> bool {
        self.closing() || *self.config.lock().unwrap() != *cfg
    }
    pub fn run(
        &self,
        machine: &str,
        endpoint: &str,
        find_codex: &dyn Fn() -> Option<PathBuf>,
        notify: &Notify,
    ) {
        let mut delay = 1;
        let mut harness = codex::Harness::default();
        let mut loaded = crate::mcp::Servers::default();
        while !self.closing() {
            let cfg = self.config.lock().unwrap().clone();
            // poll() has drained all scoped workers. Release cached threads
            // only on a tool change. Resume their original IDs on the next call.
            if loaded != cfg.mcp {
                harness = codex::Harness::default();
                self.pi.clear();
                self.open_code.clear();
                loaded = cfg.mcp.clone();
            }
            let wire = Wire::at(&cfg.name, endpoint);
            notify(Event::Status(State::Connecting, "正在连接".into()));
            let result = self.connect(&cfg, &wire, machine).and_then(|()| {
                notify(Event::Connection(Some(wire.clone())));
                let result = self.poll(&cfg, machine, &wire, notify, &mut delay, || {
                    let exe = find_codex().context("未找到 Codex，请在本机安装并登录。")?;
                    codex::probe(&exe, &cfg.workspace, &self.stop)?;
                    harness.connect(&exe, &cfg.workspace, &self.stop)
                });
                notify(Event::Connection(None));
                wire.leave();
                result
            });
            if self.changed(&cfg) {
                continue;
            }
            if let Err(err) = result {
                notify(Event::Status(
                    State::Offline,
                    format!("{err} · {delay} 秒后重连"),
                ));
                for _ in 0..delay * 5 {
                    if self.changed(&cfg) {
                        break;
                    }
                    thread::sleep(Duration::from_millis(200));
                }
                delay = (delay * 2).min(20);
            }
        }
    }
    fn connect(&self, cfg: &Config, wire: &Wire, machine: &str) -> Result<()> {
        wire.check_evaluator()
            .context("连接校验失败，请检查网络和服务端接入范围")?;
        anyhow::ensure!(!self.changed(cfg), "本机配置已变化");
        wire.register(machine, None)
    }

    // One long poll per registration. The relay admits at most one lease per
    // session, so another successful take may execute immediately. Leaving the
    // scope drains every worker before leave(), rename or reconnection.
    pub fn poll(
        &self,
        cfg: &Config,
        machine: &str,
        wire: &Wire,
        notify: &Notify,
        delay: &mut u32,
        mut probe: impl FnMut() -> Result<(codex::Client, Vec<Model>)>,
    ) -> Result<()> {
        let _journal_sender = crate::journal::start(&cfg.workspace, wire);
        let activity = Mutex::new(Activity::default());
        let recheck = AtomicBool::new(false);
        let monitor = crate::host::Monitor::start(wire.clone(), cfg.workspace.clone());
        let projects = crate::projects::start(wire.clone());
        let mut pi_cfg = cfg.clone();
        for key in cfg.mcp.unavailable() {
            pi_cfg.mcp.remove(&key);
            notify(Event::Problem(format!(
                "已跳过 MCP 服务 {key}，请核对本机环境变量"
            )));
        }
        let open_code_options = if wire.open_code() {
            match opencode::catalog(&cfg.workspace, &self.stop) {
                Ok(options) => {
                    for (name, svc) in cfg.mcp.iter() {
                        if svc.cwd.is_some() {
                            notify(Event::Problem(format!(
                                "OpenCode 的 ACP 不支持指定工作目录，已跳过 MCP 服务 {name}"
                            )));
                        }
                    }
                    options
                }
                Err(e) => {
                    if e.to_string() != "未找到 OpenCode" {
                        notify(Event::Problem(format!("OpenCode 不可用，{e}")))
                    }
                    Vec::new()
                }
            }
        } else {
            Vec::new()
        };
        let mut other_options = if wire.multi_executor() {
            match pi::prepare(&mut pi_cfg, wire, &self.stop, notify) {
                Ok(options) => options,
                Err(e) => {
                    if e.to_string() != "未找到 Pi" {
                        notify(Event::Problem(format!("Pi 不可用，{e}")))
                    }
                    Vec::new()
                }
            }
        } else {
            Vec::new()
        };

        other_options.extend(open_code_options);
        let pi_cfg = &pi_cfg;
        thread::scope(|scope| {
            let mut client: Option<codex::Client> = None;
            let mut catalog = Vec::new();
            let mut next_probe = Instant::now();
            while !self.changed(cfg) {
                if recheck.swap(false, Ordering::AcqRel)
                    || client.as_ref().is_some_and(|client| !client.alive())
                {
                    client = None;
                    next_probe = Instant::now();
                }
                if client.is_none() && Instant::now() >= next_probe {
                    let result = probe();
                    if self.changed(cfg) {
                        break;
                    }
                    catalog = other_options.clone();
                    client = None;
                    let problem = match result {
                        Ok((link, mut models)) => {
                            models.extend(catalog);
                            catalog = models;
                            client = Some(link);
                            None
                        }
                        Err(e) => Some(e),
                    };
                    wire.register(machine, (!catalog.is_empty()).then_some(catalog.as_slice()))?;
                    let mut state = activity.lock().unwrap();
                    state.ready = !catalog.is_empty();
                    state.executors = [Executor::Codex, Executor::Pi, Executor::OpenCode]
                        .into_iter()
                        .filter(|k| catalog.iter().any(|m| m.executor == *k))
                        .map(Executor::name)
                        .collect::<Vec<_>>()
                        .join("、");
                    if let Some(e) = problem
                        && catalog.is_empty()
                    {
                        notify(Event::Status(State::Setup, e.to_string()))
                    }
                    state.publish(notify);
                    next_probe = Instant::now() + Duration::from_secs(30);
                }
                let next = match wire.take_with_host(
                    || monitor.request(client.clone()),
                    |request| {
                        let _ = projects.try_send(request);
                    },
                ) {
                    Ok(next) => next,
                    Err(err) => {
                        // Do not abandon the registration (or blindly replay a
                        // lost take). Resume polling only after a worker has
                        // reconfirmed a live lease on this same connection.
                        if crate::wire::transport_lost(&err) && self.wait_for_beat(cfg, &activity) {
                            continue;
                        }
                        return Err(err).context("连接已断开");
                    }
                };
                *delay = 1;
                let Some(lease) = next else { continue };
                // The server may have exited during the long poll. This lease has
                // not yet reached turn/start, so it is safe to attach to a fresh
                // generation. Never retry a lease already sent to Codex.
                if lease.execution.executor == Executor::Codex
                    && !self.closing()
                    && client.as_ref().is_some_and(|c| !c.alive())
                {
                    match probe() {
                        Ok((link, models)) => {
                            catalog = models;
                            catalog.extend_from_slice(&other_options);
                            client = Some(link);
                            wire.register(machine, Some(&catalog))?;
                        }
                        Err(err) => {
                            recheck.store(true, Ordering::Release);
                            wire.report(&lease, "fail", json!({"text":err.to_string()}))?;
                            continue;
                        }
                    }
                }
                let link = client.clone();
                if self.closing() || (lease.execution.executor == Executor::Codex && link.is_none())
                {
                    let _ =
                        wire.report(&lease, "fail", json!({"text":"代理正在退出或执行器不可用"}));
                    break;
                };
                if let Err(e) = lease.execution.validate(&catalog) {
                    wire.report(&lease, "fail", json!({"text":e.to_string()}))?;
                    continue;
                }
                let (activity, recheck) = (&activity, &recheck);
                let task = lease.clone();
                let worker = thread::Builder::new()
                    .name("rewire-turn".into())
                    .spawn_scoped(scope, move || {
                        {
                            let mut state = activity.lock().unwrap();
                            state.active += 1;
                            state.publish(notify);
                        }
                        let mut beat = |ok| {
                            activity
                                .lock()
                                .unwrap()
                                .heartbeat(&task.call.id, ok, notify)
                        };
                        if task.execution.executor != Executor::OpenCode {
                            self.open_code.forget(&task);
                        }
                        if task.execution.executor != Executor::Pi {
                            self.pi.forget(&task);
                        }
                        let recording = crate::journal::Turn::open(&cfg.workspace, wire, &task);
                        let result = match task.execution.executor {
                            Executor::Codex => codex::execute_monitored(
                                cfg,
                                wire,
                                &task,
                                link.as_ref().expect("validated Codex client"),
                                &self.stop,
                                notify.clone(),
                                beat,
                            ),
                            Executor::OpenCode => self.open_code.execute(
                                cfg,
                                wire,
                                &task,
                                &self.stop,
                                notify.clone(),
                                &mut beat,
                            ),
                            Executor::Pi => self.pi.execute(
                                pi_cfg,
                                wire,
                                &task,
                                &self.stop,
                                notify.clone(),
                                &mut beat,
                            ),
                        };
                        let status = match &result {
                            Ok(_) => "done",
                            Err(e) if e.is::<codex::Suspension>() || e.is::<Revoked>() => "stopped",
                            Err(_) => "failed",
                        };
                        recording.finish(status);
                        self.deliver(cfg, wire, notify, &task, result, recheck);
                        let mut state = activity.lock().unwrap();
                        state.recovering.remove(&task.call.id);
                        state.active -= 1;
                        if !self.changed(cfg) {
                            state.publish(notify);
                            notify(Event::Refresh);
                        }
                    });
                if let Err(err) = worker {
                    wire.report(
                        &lease,
                        "fail",
                        json!({"text":format!("无法启动任务：{err}")}),
                    )?;
                }
            }
            Ok(())
        })
    }

    fn wait_for_beat(&self, cfg: &Config, activity: &Mutex<Activity>) -> bool {
        let since = Instant::now();
        while !self.changed(cfg) && since.elapsed() < codex::HEARTBEAT_GRACE {
            {
                let state = activity.lock().unwrap();
                if state.confirmed.is_some_and(|t| t >= since) {
                    return true;
                }
                if state.active == 0 {
                    return false;
                }
            }
            thread::sleep(Duration::from_millis(100));
        }
        false
    }

    fn deliver(
        &self,
        _cfg: &Config,
        wire: &Wire,
        notify: &Notify,
        lease: &crate::wire::Lease,
        result: Result<(String, Option<crate::wire::Usage>)>,
        recheck: &AtomicBool,
    ) {
        // Each turn owns a subscription, heartbeat, call id and receipt.
        // A revoked or failing turn must not interrupt its siblings.
        let delivered = match result {
            Ok((text, usage)) => {
                #[cfg(windows)]
                let (_, proposal) = crate::guide::split_answer(&_cfg.workspace, text);
                #[cfg(not(windows))]
                drop(text); // no interactive guide editor on the service
                let receipt = wire.finish(lease, usage);
                #[cfg(windows)]
                if receipt.is_ok()
                    && let Some(change) = proposal
                {
                    notify(Event::Guide(change))
                }
                receipt
            }
            Err(e) if e.is::<codex::Suspension>() => e
                .downcast_ref::<codex::Suspension>()
                .unwrap()
                .acknowledge(wire, lease),
            Err(e) => {
                if !e.is::<Revoked>() && lease.execution.executor == Executor::Codex {
                    recheck.store(true, Ordering::Release);
                }
                wire.report(lease, "fail", json!({"text":e.to_string()}))
            }
        };
        if let Err(e) = delivered
            && !e.is::<Revoked>()
            && !self.closing()
        {
            notify(Event::Problem(e.to_string()));
        }
    }
}
