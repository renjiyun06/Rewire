// Desktop actions and the view poller. The shared worker never starts a panel.
use crate::{
    config::Config,
    execution::Settings,
    wire::{Message, Page, Target, Wire},
};
pub use rewire_core::worker::State;
use rewire_core::worker::{Event as WorkerEvent, Worker};
use std::{
    sync::{
        Arc, Mutex,
        atomic::{AtomicBool, Ordering},
        mpsc,
    },
    thread,
    time::Duration,
};
pub enum Event {
    #[cfg(feature = "desktop")]
    Transcript(u64, crate::transcript::Snapshot),
    Progress(Arc<crate::activity::Timeline>),
    Status(State, String),
    #[cfg(feature = "desktop")]
    Delivery(String, crate::wire::Delivery),
    Chat(Page, Option<Message>, bool),
    SyncError(String, bool),
    Problem(String, bool),
    Saved(Config, Option<String>),
    Guide(crate::guide::Change),
    Stopped,
}
pub enum Action {
    Open(String),
    CreateLocal {
        owner: String,
        name: String,
        icon: String,
    },
    Send(String, Message),
    Pause {
        id: String,
        binding: String,
        version: String,
        pause: bool,
    },
    NewContext {
        id: String,
        binding: String,
        revision: String,
    },
    Save(Config, Option<crate::guide::Change>),
    Appearance {
        id: String,
        binding: String,
        version: u64,
        name: String,
        icon: String,
    },
    Configure {
        id: String,
        binding: String,
        serial: u64,
        settings: Settings,
    },
    Refresh,
}
pub(crate) type Notify = Arc<dyn Fn(Event) + Send + Sync>;
pub struct Control {
    worker: Worker,
    visible: AtomicBool,

    connection: Mutex<Option<Wire>>,
    actions: mpsc::Sender<Action>,
    #[cfg(feature = "desktop")]
    pub(crate) transcript: crate::transcript::Watcher,
}
impl Control {
    pub fn new(cfg: Config, visible: bool) -> (Arc<Self>, mpsc::Receiver<Action>) {
        let (actions, rx) = mpsc::channel();
        (
            Arc::new(Self {
                worker: Worker::new(cfg),
                visible: visible.into(),

                connection: Mutex::new(None),
                actions,
                #[cfg(feature = "desktop")]
                transcript: Default::default(),
            }),
            rx,
        )
    }
    #[cfg(feature = "desktop")]
    pub fn submit(&self, id: String, msg: Message) -> bool {
        self.actions.send(Action::Send(id, msg)).is_ok()
    }
    pub fn request(&self, action: Action) {
        let _ = self.actions.send(action);
    }
    pub fn visible(&self, value: bool) {
        self.visible.store(value, Ordering::Release);
        if value {
            self.request(Action::Refresh)
        }
    }
    pub fn closing(&self) -> bool {
        self.worker.closing()
    }
    pub fn close(&self) {
        if !self.worker.request_stop() {
            return;
        }
        // A blocked HTTP request or a full stdin pipe must not prevent exit.
        // The OS will close the private job handles even on this last-resort path.
        thread::spawn(|| {
            thread::sleep(Duration::from_secs(14));
            std::process::exit(1);
        });
        self.request(Action::Refresh);
    }
    #[cfg(feature = "desktop")]
    pub(crate) fn media_client(&self) -> Option<Wire> {
        self.connection.lock().unwrap().clone()
    }
    fn connection(&self, wire: Option<Wire>) {
        *self.connection.lock().unwrap() = wire;
        self.request(Action::Refresh);
    }
    pub fn start(self: &Arc<Self>, machine: String, rx: mpsc::Receiver<Action>, notify: Notify) {
        #[cfg(feature = "desktop")]
        self.transcript.start(notify.clone());
        let (panel, notify_panel) = (self.clone(), notify.clone());
        thread::spawn(move || panel.panel(rx, notify_panel));
        let control = self.clone();
        thread::spawn(move || {
            let result = std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| {
                let (panel, send) = (control.clone(), notify.clone());
                let events: rewire_core::worker::Notify = Arc::new(move |event| match event {
                    WorkerEvent::Connection(wire) => panel.connection(wire),
                    WorkerEvent::Refresh => panel.request(Action::Refresh),
                    WorkerEvent::Progress(t) => send(Event::Progress(t)),
                    WorkerEvent::Status(s, msg) => send(Event::Status(s, msg)),
                    WorkerEvent::Problem(msg) => send(Event::Problem(msg, false)),
                    WorkerEvent::Guide(change) => send(Event::Guide(change)),
                });
                control.worker.run(
                    &machine,
                    crate::config::ENDPOINT,
                    &crate::config::find_codex,
                    &events,
                )
            }));
            if result.is_err() {
                eprintln!("agent worker stopped unexpectedly");
            }
            notify(Event::Stopped);
        });
    }
    // Separate from the long poll and the Codex turn: a slow call cannot block
    // switching sessions. Every request uses the current registration instance.
    fn panel(&self, rx: mpsc::Receiver<Action>, notify: Notify) {
        let mut selected = String::new();
        let mut revision = String::new();
        let mut groups = Vec::new();
        let mut profile = None;
        let mut control: Option<crate::wire::SessionControl> = None;
        let mut can_start_context = false;
        let mut local_thread: Option<String> = None;
        let mut usage = None;
        let mut local_usage = None;
        #[cfg(feature = "desktop")]
        let mut reader = crate::transcript::UsageTail::default();
        let mut binding = String::new();
        let mut last_error = String::new();
        while !self.closing() {
            let action = if self.visible.load(Ordering::Acquire) {
                match rx.recv_timeout(Duration::from_secs(2)) {
                    Ok(a) => a,
                    Err(mpsc::RecvTimeoutError::Timeout) => Action::Refresh,
                    Err(_) => return,
                }
            } else {
                match rx.recv() {
                    Ok(a) => a,
                    Err(_) => return,
                }
            };
            if self.closing() {
                return;
            }
            let mut appearance = None;
            let mut change = None;
            let mut context = None;
            let mut toggle = None;
            let (create, message, explicit) = match action {
                Action::Pause {
                    id,
                    binding,
                    version,
                    pause,
                } => {
                    if id.is_empty()
                        || id != selected
                        || !control
                            .as_ref()
                            .is_some_and(|c| c.version == version && c.paused != pause)
                    {
                        notify(Event::SyncError("会话已变化，请重新核对".into(), true));
                        revision.clear();
                        continue;
                    }
                    toggle = Some((binding, version, pause));
                    (None, None, true)
                }
                Action::NewContext {
                    id,
                    binding,
                    revision: expected,
                } => {
                    if id.is_empty() || id != selected || expected != revision || !can_start_context
                    {
                        notify(Event::SyncError("会话已变化，请重新核对".into(), true));
                        revision.clear();
                        continue;
                    }
                    context = Some((binding, expected));
                    (None, None, true)
                }
                Action::Appearance {
                    id,
                    binding,
                    version,
                    name,
                    icon,
                } => {
                    if id.is_empty() || id != selected {
                        notify(Event::SyncError("目标会话已变化，请核对".into(), true));
                        revision.clear();
                        continue;
                    }
                    appearance = Some((binding, version, name, icon));
                    (None, None, true)
                }
                Action::Configure {
                    id,
                    binding,
                    serial,
                    settings,
                } => {
                    if id != selected || id.is_empty() {
                        notify(Event::SyncError("目标会话已变化，请核对".into(), true));
                        revision.clear();
                        continue;
                    }
                    change = Some((binding, serial, settings));
                    (None, None, true)
                }
                Action::Save(cfg, change) => {
                    let mut stored = self.worker.config();
                    let error = stored
                        .apply(cfg, change.as_ref())
                        .err()
                        .map(|e| format!("{e:#}"));
                    self.worker.update(stored.clone());
                    notify(Event::Saved(stored, error));
                    continue;
                }
                Action::Open(id) => {
                    selected = id;
                    revision.clear();
                    (None, None, true)
                }
                Action::CreateLocal { owner, name, icon } => {
                    (Some((owner, name, icon)), None, true)
                }
                Action::Send(id, msg) => {
                    if id != selected || id.is_empty() {
                        notify(Event::SyncError("请核对目标会话后再发送".into(), true));
                        revision.clear();
                        continue;
                    }
                    (None, Some(msg), true)
                }
                Action::Refresh if !self.visible.load(Ordering::Acquire) => continue,
                Action::Refresh => (None, None, false),
            };
            let Some(wire) = self.connection.lock().unwrap().clone() else {
                if explicit {
                    notify(Event::SyncError("暂时离线，草稿已保留".into(), true))
                }
                revision.clear();
                continue;
            };
            let target = match &create {
                Some((owner, name, icon)) => Target::NewLocal { owner, name, icon },
                None if selected.is_empty() => Target::LocalMain,
                None => Target::Session(&selected),
            };
            let known = if explicit { "" } else { &revision };
            let browsing =
                appearance.is_none() && toggle.is_none() && change.is_none() && context.is_none();
            let result = if let Some((binding, version, name, icon)) = appearance {
                wire.set_appearance(&selected, &binding, version, &name, &icon)
            } else if let Some((binding, version, pause)) = toggle {
                wire.set_paused(&selected, &binding, &version, pause)
            } else if let Some((binding, expected)) = context {
                wire.new_context(&selected, &binding, &expected)
            } else {
                match change {
                    Some((binding, serial, settings)) => {
                        wire.configure(&selected, &binding, serial, &settings)
                    }
                    None => wire.page(
                        target,
                        known,
                        message.as_ref(),
                        local_thread
                            .as_deref()
                            .zip(local_usage)
                            .filter(|_| !explicit)
                            .map(|(thread, u)| (selected.as_str(), thread, u)),
                        #[cfg(feature = "desktop")]
                        |stage| {
                            if let Some(msg) = &message {
                                notify(Event::Delivery(msg.request.clone(), stage));
                            }
                        },
                    ),
                }
            };
            if !self
                .connection
                .lock()
                .unwrap()
                .as_ref()
                .is_some_and(|now| now.instance == wire.instance)
            {
                revision.clear();
                if explicit {
                    notify(Event::SyncError(
                        "本机连接已变化，请先核对会话记录".into(),
                        true,
                    ))
                }
                continue;
            }
            match result {
                Ok(mut page) => {
                    // Only browse requests the local binding. Other operations
                    // can reuse it only for the very same session and context.
                    if let Some(view) = &mut page.view
                        && !browsing
                        && view.id == selected
                        && view.binding == binding
                    {
                        view.local_thread_id.clone_from(&local_thread);
                        view.usage = usage;
                    }
                    local_usage = None;
                    if let Some(view) = &mut page.view {
                        view.usage = view
                            .usage
                            .and_then(|u| crate::wire::Usage::new(u.used, u.window));
                        #[cfg(feature = "desktop")]
                        if let Some(thread) = view.local_thread_id.as_deref()
                            && crate::wire::locate(&page.groups, &view.id)
                                .is_some_and(|(g, _)| g.local)
                        {
                            let workspace = self.worker.config().workspace;
                            local_usage = reader.current(thread, &workspace);
                            view.usage = local_usage.or(view.usage);
                        }
                    }
                    let next = page.view.as_ref().map_or("", |v| v.revision.as_str());
                    // A result can be visible before the lease finishes, with no revision change.
                    let available = page.view.as_ref().is_some_and(|v| v.can_start_context);
                    let changed = explicit
                        || usage != page.view.as_ref().and_then(|v| v.usage)
                        || local_thread.as_ref()
                            != page.view.as_ref().and_then(|v| v.local_thread_id.as_ref())
                        || can_start_context != available
                        || !last_error.is_empty()
                        || revision != next
                        || profile.as_ref()
                            != page.view.as_ref().and_then(|v| v.execution.as_ref())
                        || control.as_ref() != page.view.as_ref().and_then(|v| v.control.as_ref())
                        || groups != page.groups;
                    last_error.clear();
                    if changed {
                        // Keep polling the same ID when it disappears from the directory.
                        if let Some(view) = &page.view {
                            selected.clone_from(&view.id);
                        }
                        usage = page.view.as_ref().and_then(|v| v.usage);
                        control = page.view.as_ref().and_then(|v| v.control.clone());
                        local_thread = page.view.as_ref().and_then(|v| v.local_thread_id.clone());
                        binding = page
                            .view
                            .as_ref()
                            .map_or_else(String::new, |v| v.binding.clone());
                        profile = page.view.as_ref().and_then(|v| v.execution.clone());
                        groups.clone_from(&page.groups);
                        can_start_context = available;
                        revision = next.into();
                        notify(Event::Chat(page, message, explicit));
                    }
                }
                Err(e) => {
                    let msg = e.to_string();
                    if explicit || last_error != msg {
                        last_error = msg.clone();
                        notify(Event::SyncError(msg, explicit))
                    }
                }
            }
        }
    }
}
