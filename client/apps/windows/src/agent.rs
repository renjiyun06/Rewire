// Desktop actions and the view poller. The shared worker never starts a panel.
use crate::{
    activity::remote::Watch,
    config::Config,
    execution::Settings,
    wire::{ArchiveRequest, CreateTarget, Message, Page, PinRequest, Target, Wire},
};
pub use rewire_core::worker::State;
use rewire_core::worker::{Event as WorkerEvent, Worker};
use std::{
    sync::{
        Arc, Condvar, Mutex,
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
    Host(Arc<str>, Result<Arc<rewire_core::host::Frame>, String>),
    Remote(Watch, Option<Arc<crate::activity::Timeline>>),
    Status(State, String),
    #[cfg(feature = "desktop")]
    Delivery(String, crate::wire::Delivery),
    Chat(Page, Option<Message>, bool),
    DirectoryError(String),
    SyncError(String, bool),
    Problem(String, bool),
    Saved(Config, Option<String>),
    Guide(crate::guide::Change),
    Stopped,
}
pub enum Action {
    Open(String),
    Pin(PinRequest),
    Organize(crate::wire::LayoutRequest),
    Archive(ArchiveRequest),
    CreateSession {
        target: CreateTarget,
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
    Cancel {
        id: String,
        binding: String,
        version: String,
        call_id: String,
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
    Unlock,
}
pub(crate) type Notify = Arc<dyn Fn(Event) + Send + Sync>;
pub struct Control {
    worker: Worker,
    pub(crate) replies: crate::replies::Replies,
    visible: AtomicBool,
    panel_owner: AtomicBool,

    connection: Mutex<Option<Wire>>,
    watching: Mutex<Option<Watch>>,
    watch_changed: Condvar,
    host: Mutex<Option<Arc<str>>>,
    host_changed: Condvar,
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
                replies: Default::default(),
                visible: visible.into(),
                panel_owner: false.into(),

                connection: Mutex::new(None),
                watching: Default::default(),
                watch_changed: Default::default(),
                host: Default::default(),
                host_changed: Default::default(),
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
    // Only the local panel is gated. Worker::run, lease polling and model startup
    // must be available with no interactive user, including --tray launches.
    pub fn authorized(&self) -> bool {
        self.panel_owner.load(Ordering::Acquire)
    }
    fn viewing(&self) -> bool {
        self.authorized() && self.visible.load(Ordering::Acquire)
    }
    pub fn panel_access(&self, owner: bool) {
        self.panel_owner.store(owner, Ordering::Release);
        if owner {
            self.request(Action::Unlock);
        } else {
            self.watch(None);
            self.host(None);
            self.replies.forget();
        }
    }
    pub fn visible(&self, value: bool) {
        {
            let _guard = self.watching.lock().unwrap();
            self.visible.store(value, Ordering::Release);
            self.watch_changed.notify_one();
        }
        {
            let _guard = self.host.lock().unwrap();
            self.host_changed.notify_one();
        }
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
        self.replies.stop();
        self.watch(None);
        self.host(None);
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
        if !self.authorized() {
            return None;
        }
        self.connection.lock().unwrap().clone()
    }
    fn connection(&self, wire: Option<Wire>) {
        *self.connection.lock().unwrap() = wire;
        self.host_changed.notify_one();
        self.watch(None);
        self.request(Action::Refresh);
    }
    pub fn host(&self, target: Option<Arc<str>>) {
        *self.host.lock().unwrap() = target;
        self.host_changed.notify_one();
    }
    // Each open gets a fresh Arc, even on the same host. Never display a
    // response from a previous page or a previous transport generation.
    fn host_loop(&self, notify: Notify) {
        let mut wanted = self.host.lock().unwrap();
        loop {
            if self.closing() {
                return;
            }
            let Some(target) = wanted.clone().filter(|_| self.viewing()) else {
                wanted = self.host_changed.wait(wanted).unwrap();
                continue;
            };
            drop(wanted);
            let start = std::time::Instant::now();
            let wire = self.connection.lock().unwrap().clone();
            let result = match wire.as_ref() {
                Some(wire) => rewire_core::host::Frame::read(wire, &target)
                    .map(Arc::new)
                    .map_err(|e| e.to_string()),
                None => Err("本机代理正在连接".into()),
            };
            wanted = self.host.lock().unwrap();
            let matches =
                |v: &Option<Arc<str>>| v.as_ref().is_some_and(|id| Arc::ptr_eq(&target, id));
            let current = self
                .connection
                .lock()
                .unwrap()
                .as_ref()
                .map(|w| w.instance.clone());
            if matches(&wanted)
                && self.viewing()
                && current.as_deref() == wire.as_ref().map(|w| w.instance.as_str())
            {
                drop(wanted);
                notify(Event::Host(target.clone(), result));
                wanted = self.host.lock().unwrap();
                if matches(&wanted) {
                    let rest = Duration::from_secs(2).saturating_sub(start.elapsed());
                    wanted = self.host_changed.wait_timeout(wanted, rest).unwrap().0;
                }
            }
        }
    }
    pub fn watch(&self, target: Option<Watch>) {
        *self.watching.lock().unwrap() = target;
        self.watch_changed.notify_one();
    }
    // One reader per desktop. Never wait for activity on the view poller,
    // the UI thread or a worker responsible for execution heartbeats.
    fn watch_loop(&self, notify: Notify) {
        let mut previous = None;
        let mut snapshot = None;
        while !self.closing() {
            let target = {
                let mut wanted = self.watching.lock().unwrap();
                while wanted.is_none() || !self.viewing() {
                    if self.closing() {
                        return;
                    }
                    previous = None;
                    snapshot = None;
                    wanted = self.watch_changed.wait(wanted).unwrap();
                }
                wanted.clone().unwrap()
            };
            if previous.as_ref() != Some(&target) {
                snapshot = None;
                previous = Some(target.clone());
            }
            let Some(wire) = self.connection.lock().unwrap().clone() else {
                thread::sleep(Duration::from_millis(200));
                continue;
            };
            let failed = target.read(&wire, &mut snapshot).is_err();
            if failed {
                snapshot = None;
            }
            if self.watching.lock().unwrap().as_ref() != Some(&target)
                || !self.viewing()
                || !self
                    .connection
                    .lock()
                    .unwrap()
                    .as_ref()
                    .is_some_and(|w| w.instance == wire.instance)
            {
                previous = None;
                continue;
            }
            notify(Event::Remote(target, snapshot.clone().map(Arc::new)));
            if failed {
                thread::sleep(Duration::from_millis(500));
            }
        }
    }
    pub fn start(self: &Arc<Self>, machine: String, rx: mpsc::Receiver<Action>, notify: Notify) {
        let desk = self.clone();
        if thread::Builder::new()
            .name("session-replies".into())
            .spawn(move || {
                desk.replies.run(
                    || desk.media_client(),
                    |reply| {
                        if desk.authorized() {
                            crate::replies::show(reply);
                        }
                    },
                )
            })
            .is_err()
        {
            self.replies.stop();
        }
        #[cfg(feature = "desktop")]
        self.transcript.start(notify.clone(), Arc::downgrade(self));
        let (reader, events) = (self.clone(), notify.clone());
        thread::spawn(move || reader.watch_loop(events));
        let (hosts, events) = (self.clone(), notify.clone());
        thread::spawn(move || hosts.host_loop(events));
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
        let mut activity_stream = None;
        let mut usage = None;
        let mut local_usage = None;
        #[cfg(feature = "desktop")]
        let mut reader = crate::usage::UsageTail::default();
        let mut binding = String::new();
        let mut last_error = String::new();
        while !self.closing() {
            let action = if self.viewing() {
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
            if !self.authorized() {
                // Drop a stale panel request after locking. The worker uses a separate channel.
                revision.clear();
                continue;
            }
            let mut appearance = None;
            let mut change = None;
            let mut context = None;
            let mut toggle = None;
            let mut cancel = None;
            let mut archive = None;
            let mut pin = None;
            let mut organize = None;
            let (create, message, explicit) = match action {
                Action::Organize(request) => {
                    organize = Some(request);
                    (None, None, true)
                }
                Action::Pin(request) => {
                    pin = Some(request);
                    (None, None, true)
                }
                Action::Archive(request) => {
                    archive = Some(request);
                    (None, None, true)
                }
                Action::Cancel {
                    id,
                    binding: expected,
                    version,
                    call_id,
                } => {
                    if id.is_empty()
                        || id != selected
                        || binding != expected
                        || !control.as_ref().is_some_and(|c| {
                            c.version == version
                                && c.cancellable().is_some_and(|call| call.id == call_id)
                        })
                    {
                        notify(Event::SyncError(
                            "本次调用已变化，请核对最新状态".into(),
                            true,
                        ));
                        revision.clear();
                        self.request(Action::Refresh);
                        continue;
                    }
                    cancel = Some((expected, version, call_id));
                    (None, None, true)
                }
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
                Action::CreateSession { target, name, icon } => {
                    (Some((target, name, icon)), None, true)
                }
                Action::Send(id, msg) => {
                    if id != selected || id.is_empty() {
                        notify(Event::SyncError("请核对目标会话后再发送".into(), true));
                        revision.clear();
                        continue;
                    }
                    (None, Some(msg), true)
                }
                Action::Unlock => {
                    revision.clear();
                    last_error.clear();
                    if !self.viewing() {
                        continue;
                    }
                    (None, None, false)
                }
                Action::Refresh if !self.viewing() => continue,
                Action::Refresh => (None, None, false),
            };
            let Some(wire) = self.connection.lock().unwrap().clone() else {
                if archive.is_some() || pin.is_some() || organize.is_some() {
                    notify(Event::DirectoryError("本机暂时离线，请重连后再试".into()));
                } else if explicit {
                    notify(Event::SyncError("暂时离线，草稿已保留".into(), true))
                }
                revision.clear();
                continue;
            };
            // The row need not be the open conversation. Refresh the original
            // selection without replaying a directory change on a lost response.
            let directory = if let Some(request) = organize {
                Some(request.check(&groups).and_then(|_| wire.organize(&request)))
            } else if let Some(request) = pin {
                Some(
                    request
                        .check(&groups)
                        .and_then(|_| wire.set_pinned(&request)),
                )
            } else {
                archive.map(|request| {
                    request
                        .check(&groups)
                        .and_then(|_| wire.set_archived(&request))
                })
            };
            if let Some(result) = directory {
                revision.clear();
                if let Err(err) = result {
                    notify(Event::DirectoryError(err.to_string()));
                    self.request(Action::Refresh);
                    continue;
                }
            }
            let target = match &create {
                Some((target, name, icon)) => Target::NewSession { target, name, icon },
                None if selected.is_empty() => Target::LocalMain,
                None => Target::Session(&selected),
            };
            let known = if explicit { "" } else { &revision };
            let browsing = appearance.is_none()
                && toggle.is_none()
                && cancel.is_none()
                && change.is_none()
                && context.is_none();
            let result = if let Some((binding, version, name, icon)) = appearance {
                wire.set_appearance(&selected, &binding, version, &name, &icon)
            } else if let Some((binding, version, pause)) = toggle {
                wire.set_paused(&selected, &binding, &version, pause)
            } else if let Some((binding, version, call_id)) = &cancel {
                wire.cancel_call(&selected, binding, version, call_id)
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
            // A send may have succeeded even if its HTTP response or the
            // registration was lost. Only the matching history row can alert.
            if let Some(msg) = &message {
                self.replies.track(&selected, &msg.request, None);
            }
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
                    self.replies.observe(&page);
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
                    let stream = page.view.as_ref().and_then(|v| v.activity_stream.as_ref());
                    let changed = explicit
                        || activity_stream.as_ref() != stream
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
                        activity_stream = stream.cloned();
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
                    if cancel.is_some() {
                        // Refresh after an uncertain outcome, never repeat the cancellation.
                        revision.clear();
                        self.request(Action::Refresh);
                    }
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
