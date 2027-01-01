mod brand;
mod guide_ui;
mod local_ui;
mod markdown;
mod mcp_ui;
mod reply_files;
use crate::{
    agent::{Action, Control, Event, State},
    config::{Config, VERSION},
    host_label::{agent_id, agent_title},
    instance::Instance,
    message_time::MessageTime,
    wire::{CreateTarget, Delivery, Group, Message, Turn, locate},
};
use anyhow::{Result, anyhow};
use local_ui::{Destination, settings};
use rune::{
    AppSpec, Color, Cx, El, Icon, Pixels, ScrollSpec, SurfaceFit, TextEdit, TextStyle, Tray,
    TrayEvent, TrayIcon, TrayItem, TraySpec, Tx, col, el, hex, icon, row, text, text_input,
};
use std::{
    collections::HashMap,
    sync::{Arc, Mutex},
    thread,
};
include!("../../../../design/generated/rewire.rs");
use rw::*;
const TITLEBAR_HEIGHT: f32 = CHAT_CAPTION;
const SIDEBAR_WIDTH: f32 = CHAT_SIDEBAR;
const SIDEBAR: &str = COLOR_RAIL;
const LOGO: &[u8] = include_bytes!("../../../assets/rewire.png");
const INK: &str = COLOR_PRIMARY;
const SUB: &str = COLOR_SECONDARY;
const QUIET: &str = COLOR_QUIET;
const ACTION: &str = COLOR_ACTION;
const TINT: &str = COLOR_SELECTED;
const LINE: &str = COLOR_LINE;
const WHITE: &str = COLOR_CANVAS;
const DANGER: &str = COLOR_ERROR;
include!("../../../../design/generated/action-icons.rs");
mod activity_ui;
mod archive_ui;
mod caption;
mod composer;
mod context_ui;
mod direct;
mod execution_ui;
mod folders;
mod host_ui;
mod login;
mod overview;
mod projects;
mod queue_ui;
mod recording;
mod session_editor;
mod sidebar_size;
mod transcript_ui;
// Two opposing arcs keep the spinner centered at small icon sizes.
fn spinner(size: f32, color: &str) -> El {
    icon(&SPINNER, size)
        .color(c(color))
        .looping(rune::LoopSpec::rotation(1.0))
}
fn c(code: &str) -> Color {
    hex(code).unwrap()
}
fn font(size: f32, weight: f32) -> TextStyle {
    let leading = match size {
        TYPE_NOTE => LEADING_NOTE,
        TYPE_UI => LEADING_UI,
        TYPE_TITLE => LEADING_TITLE,
        _ => LEADING_BODY,
    };
    TextStyle::new(size, weight).lh(leading)
}
fn label(t: impl Into<String>, size: f32, weight: f32, color: &str) -> El {
    text(t.into()).font(font(size, weight)).color(c(color))
}
fn line() -> El {
    el().w_full().h(CONTROL_STROKE).fill(c(LINE))
}
fn space() -> El {
    el().grow(1.0)
}
fn button(
    id: &'static str,
    caption: &'static str,
    primary: bool,
    f: impl Fn(&mut Desktop, &mut Tx) + 'static,
) -> El {
    button_face(id, caption, primary)
        .focusable(true)
        .hover(c(if primary {
            COLOR_ACTION_HOVER
        } else {
            COLOR_HOVER
        }))
        .on_press(f)
}
fn button_frame(id: &'static str, caption: &'static str, primary: bool) -> El {
    let color = if primary { ACTION } else { WHITE };
    row()
        .key(id)
        .role("button")
        .label(caption)
        .center()
        .radius(RADIUS_ROW)
        .fill(c(color))
        .border(
            CONTROL_STROKE,
            c(if primary { ACTION } else { COLOR_OUTLINE }),
        )
}
fn button_face(id: &'static str, caption: &'static str, primary: bool) -> El {
    button_frame(id, caption, primary)
        .h(CONTROL_NORMAL)
        .px(SPACE_MD)
        .child(label(
            caption,
            TYPE_UI,
            WEIGHT_CONTROL,
            if primary { WHITE } else { SUB },
        ))
}
// Move the whole editor between sessions, including undo data, attachment
// bytes and any pending insert. Never reconstruct a draft from plain text.
#[derive(Default)]
struct StoredDraft {
    edit: TextEdit,
    media: composer::State,
    send_issue: Option<String>,
}
struct Submission {
    message: Message,
    revision: u64,
}
struct Desktop {
    ctl: Arc<Control>,
    cfg: Config,
    logo: brand::Mark,
    login: login::Form,
    direct: direct::State,
    overview: overview::Panel,
    state: State,
    detail: String,
    selected: String,
    heading: String,
    groups: Vec<Group>,
    archive: archive_ui::Archive,
    folders: folders::State,
    projects: projects::State,
    session_images: HashMap<String, Pixels>,
    binding: Option<String>,
    revision: String,
    can_start_context: bool,
    context: Option<context_ui::Confirmation>,
    usage: Option<crate::wire::Usage>,
    usage_open: bool,
    host: Option<host_ui::Page>,
    pausing: bool,
    cancelling: Option<String>,
    appearance: Option<session_editor::Editor>,
    turns: Vec<Turn>,
    files: reply_files::State,
    activity: activity_ui::Panel,
    transcript: transcript_ui::Panel,
    control: Option<crate::wire::SessionControl>,
    pending: bool,
    stored: bool,
    error: String,
    settings: bool,
    profile: Option<crate::execution::Profile>,
    editor: Option<execution_ui::Editor>,
    sidebar_collapsed: bool,
    sidebar_size: sidebar_size::Width,
    menu: Option<caption::Menu>,
    guide: guide_ui::Panel,
    mcp: mcp_ui::Panel,
    name: TextEdit,

    media: composer::State,
    draft: TextEdit,
    drafts: HashMap<String, StoredDraft>,
    sent: HashMap<String, Submission>,
    sending: Option<Delivery>,
    send_issue: Option<String>,
    working: bool,
    departure: Option<Destination>,
}
impl Desktop {
    fn init(cfg: Config, ctl: Arc<Control>, icon: TrayIcon) -> Self {
        Self {
            ctl,
            logo: brand::Mark::new(icon),
            login: login::Form::default(),
            direct: Default::default(),
            overview: Default::default(),
            name: TextEdit::new(&cfg.name),

            heading: format!("{} · 会话", cfg.name),
            cfg,
            state: State::Connecting,
            detail: "正在连接".into(),
            selected: String::new(),
            groups: Vec::new(),
            archive: Default::default(),
            folders: Default::default(),
            projects: Default::default(),
            session_images: HashMap::new(),
            binding: None,
            revision: String::new(),
            can_start_context: false,
            context: None,
            usage: None,
            usage_open: false,
            host: None,
            pausing: false,
            cancelling: None,
            appearance: None,
            turns: Vec::new(),
            files: Default::default(),
            activity: activity_ui::Panel::default(),
            transcript: transcript_ui::Panel::default(),
            control: None,
            pending: false,
            stored: true,
            error: String::new(),
            settings: false,
            profile: None,
            editor: None,
            sidebar_collapsed: false,
            sidebar_size: Default::default(),
            menu: None,
            guide: guide_ui::Panel::default(),
            mcp: mcp_ui::Panel::default(),
            media: composer::State::default(),
            draft: TextEdit::new(""),
            drafts: HashMap::new(),
            sent: HashMap::new(),
            sending: None,
            send_issue: None,
            working: false,
            departure: None,
        }
    }
    fn badge(&self) -> (&'static str, &'static str) {
        match self.state {
            State::Connecting => ("正在连接", QUIET),
            State::Reconnecting => ("正在重连", QUIET),
            State::Ready => ("已就绪", SUB),
            State::Busy => ("执行中", ACTION),
            State::Offline => ("连接断开", DANGER),
            State::Setup => ("待配置", DANGER),
            State::Stopping => ("正在退出", SUB),
        }
    }
    fn receive(&mut self, event: Event) {
        match event {
            Event::Transcript(generation, snapshot) => {
                self.transcript.receive(generation, snapshot);
                return;
            }
            Event::Status(state, detail) => {
                if matches!(state, State::Offline | State::Stopping | State::Connecting) {
                    self.overview.disconnected = true;
                    self.activity.bind(None);
                    self.ctl.watch(None);
                    self.show_transcript(false);
                    self.usage = None;
                    self.usage_open = false;
                    if let Some(page) = &mut self.host {
                        page.data = Some(Err("本机代理正在重新连接".into()));
                    }
                }
                if !self.ctl.closing() {
                    self.logo.status(self.state, state);
                    self.state = state;
                    self.detail = detail
                }
            }
            Event::Delivery(request, stage) => {
                if self.sending.is_some()
                    && self
                        .sent
                        .get(&self.selected)
                        .is_some_and(|m| m.message.request == request)
                {
                    self.sending = Some(stage);
                }
                return;
            }
            Event::Progress(t) => self.activity.update(t),
            Event::Host(target, result) => {
                if let Some(page) = &mut self.host
                    && Arc::ptr_eq(&page.id, &target)
                {
                    page.data = Some(result);
                }
                return;
            }
            Event::Remote(target, value) => {
                self.activity.receive(target, value);
                return;
            }
            Event::Guide(change) => self.guide.receive(change),
            Event::Stopped => {}
            Event::Saved(cfg, error) => self.saved(cfg, error),
            Event::Problem(error, explicit) => {
                self.error = error;
                if explicit {
                    self.working = false;
                }
            }
            Event::DirectoryError(reason) => {
                self.archive.issue = Some(reason);
                self.working = false;
            }
            Event::SyncError(error, explicit) => {
                self.activity.bind(None);
                self.ctl.watch(None);
                self.binding = None;
                self.bind_transcript();
                if !explicit {
                    self.overview.disconnected = true;
                }
                if explicit && self.sending.is_some() {
                    if let Some(send) = self.sent.get(&self.selected) {
                        self.overview
                            .uncertain
                            .insert(self.selected.clone(), send.message.request.clone());
                        self.overview.next = 0.;
                    }
                    // Polling reconnects automatically. Do not lose the reason
                    // for the failed send when the first healthy poll arrives.
                    self.send_issue = Some(if error.contains("草稿已保留") {
                        error
                    } else {
                        format!("{error}。草稿已保留，请核对记录后重试。")
                    });
                    self.error.clear();
                } else {
                    self.error = error;
                }
                if explicit {
                    self.working = false;
                }
            }
            Event::Chat(page, sent, explicit) => {
                // A refresh of the previous selection can finish while Open is queued.
                if !explicit
                    && !self.selected.is_empty()
                    && page.view.as_ref().is_some_and(|v| v.id != self.selected)
                {
                    return;
                }
                let watch = crate::activity::remote::Watch::for_page(&page);
                self.overview.directory(&self.groups, &page.groups);
                self.groups = page.groups;
                self.folders.refresh(&self.groups);
                self.projects.refresh(&self.groups);
                if self.archive.menu.as_ref().is_some_and(|r| {
                    locate(&self.groups, &r.id)
                        .and_then(|(g, row)| archive_ui::RowMenu::for_session(g, row))
                        .as_ref()
                        != Some(r)
                }) {
                    self.archive.menu = None;
                }
                session_editor::refresh_images(self);
                self.binding = None;
                if let Some(view) = page.view {
                    self.select(&view.id);
                    self.profile = view.execution;
                    if let Some(turns) = view.turns {
                        self.turns = turns;
                    }
                    self.pending = view.pending;
                    self.control = view.control;
                    self.usage = view.usage;
                    self.stored = view.stored;
                    self.binding = Some(view.binding);
                    self.bind_transcript();
                    self.revision = view.revision;
                    self.can_start_context = view.can_start_context;
                    if self.archived() {
                        self.profile = None;
                        self.control = None;
                        self.can_start_context = false;
                    }
                    // A lost final HTTP response can still be confirmed by the
                    // next full history read. Never match on text or duration.
                    let confirmed = self.sent.get(&self.selected).is_some_and(|submission| {
                        let request = &submission.message.request;
                        sent.as_ref().is_some_and(|m| &m.request == request)
                            || (self.sending.is_none()
                                && self
                                    .turns
                                    .iter()
                                    .any(|t| t.request.as_ref() == Some(request)))
                    });
                    if confirmed {
                        self.overview.uncertain.remove(&self.selected);
                    }
                    if confirmed && let Some(submission) = self.sent.remove(&self.selected) {
                        // A new draft can have exactly the same words as a
                        // previous send whose acknowledgement was delayed.
                        if self.draft.content_revision() == submission.revision
                            && !self.media.inserting()
                        {
                            composer::accepted(self, &submission.message);
                        }
                        self.send_issue = None;
                    }
                } else {
                    self.bind_transcript();
                }
                self.activity.bind(watch);
                activity_ui::subscribe(self);
                if explicit {
                    self.working = false;
                    self.editor = None;
                    self.appearance = None;
                }
                if !self.settings
                    && ((self.editor.is_none() && self.appearance.is_none()) || explicit)
                {
                    self.error.clear();
                }
            }
        }
        if self.binding.is_none() {
            self.usage_open = false;
            self.usage = None;
        }
        if !self.working {
            self.sending = None;
            self.pausing = false;
            self.cancelling = None;
        }
        context_ui::dismiss_if_stale(self);
    }
    fn edit_for(&mut self, id: &str) -> &mut TextEdit {
        // Rune may retire the old field after the sidebar has changed selection.
        if id.is_empty() || self.selected == id {
            &mut self.draft
        } else {
            &mut self.drafts.entry(id.to_owned()).or_default().edit
        }
    }
    fn select(&mut self, id: &str) {
        let Some((group, session)) = locate(&self.groups, id) else {
            return;
        };
        // Cache the visible target so losing a peer never relabels its draft.
        self.heading = format!("{} · {}", agent_title(&self.groups, group), session.name);
        let archived = session.archived_at.is_some();
        let pending = session.pending;
        if self.selected == id && archived && !self.archived() {
            self.media.suspend();
            self.editor = None;
            self.context = None;
            self.usage_open = false;
            self.show_transcript(false);
        }
        if self.selected == id && !archived && self.archived() {
            self.archive.showing = false;
        }
        self.archive.read_only = archived;
        if self.selected != id {
            self.activity.bind(None);
            self.ctl.watch(None);
            self.activity.reset_headline();
            self.archive.showing = archived;
            self.archive.issue = None;
            self.show_transcript(false);
            // Text typed before the first directory response is for local main.
            if !self.selected.is_empty() {
                self.media.suspend();
                let next = self.drafts.remove(id).unwrap_or_default();
                let previous = StoredDraft {
                    edit: std::mem::replace(&mut self.draft, next.edit),
                    media: std::mem::replace(&mut self.media, next.media),
                    send_issue: std::mem::replace(&mut self.send_issue, next.send_issue),
                };
                self.drafts.insert(self.selected.clone(), previous);
            }
            self.context = None;
            self.usage_open = false;
            self.usage = None;
            self.appearance = None;
            self.can_start_context = false;
            self.revision.clear();
            self.overview.leave();
            self.selected = id.to_owned();
            self.profile = None;
            self.editor = None;
            self.turns.clear();
            self.files = Default::default();
            self.pending = pending;
            self.control = None;
            self.transcript.reset_tab();
            self.stored = true;
            self.binding = None;
        }
    }
    fn open_reply(&mut self, id: &str, tx: &mut Tx) {
        // A late click should not dismiss a dialog, stop a recording, or
        // redirect the user to another session with the same display name.
        if !self.ctl.authorized()
            || self.working
            || self.departure.is_some()
            || self.folders.editing()
            || self.projects.editing()
            || self.direct.creating()
            || self.appearance.is_some()
            || self.editor.is_some()
            || self.context.is_some()
            || self.media.busy()
            || locate(&self.groups, id).is_none()
        {
            return;
        }
        self.archive.menu = None;
        self.folders.popup = None;
        self.show_transcript(false);
        self.usage_open = false;
        self.navigate(Destination::Session(id.to_owned()), tx);
    }
    fn open(&mut self, id: &str) {
        if self.working || locate(&self.groups, id).is_none() {
            return;
        }
        self.guide.leave();
        self.editor = None;
        self.settings = false;
        self.error.clear();
        self.select(id);
        self.working = true;
        self.ctl.request(Action::Open(id.to_owned()));
    }
    fn too_long(&self) -> bool {
        composer::too_long(self)
    }
    fn session_ready(&self) -> bool {
        self.in_chat()
            && !self.archived()
            && matches!(self.state, State::Ready | State::Busy | State::Setup)
            && self.binding.is_some()
            && locate(&self.groups, &self.selected)
                .is_some_and(|(g, _)| g.ready && (!g.local || self.state != State::Setup))
            && !self.working
            && self.editor.is_none()
            && self.appearance.is_none()
            && (!self.pending || self.control.is_some())
    }
    fn can_send(&self) -> bool {
        self.session_ready()
            && self.context.is_none()
            && !self.usage_open
            && !self.draft.text.trim().is_empty()
            && !self.media.busy()
            && !self.too_long()
    }
    fn send(&mut self) {
        if !self.can_send() {
            return;
        }
        let (text, parts) = match composer::payload(self) {
            Ok(p) => p,
            Err(e) => {
                self.media.status = e.to_string();
                return;
            }
        };
        let request = self
            .sent
            .get(&self.selected)
            .map(|submission| &submission.message)
            .filter(|m| {
                m.text == text && m.parts == parts && self.binding.as_ref() == Some(&m.binding)
            })
            .map(|m| m.request.clone())
            .unwrap_or_else(|| uuid::Uuid::new_v4().to_string());
        let msg = Message {
            parts,
            request,
            text,
            binding: self.binding.clone().unwrap(),
        };
        self.sending = Some(if msg.parts.is_empty() {
            Delivery::Sending
        } else {
            Delivery::Uploading(None)
        });
        self.overview.uncertain.remove(&self.selected);
        self.sent.insert(
            self.selected.clone(),
            Submission {
                message: msg.clone(),
                revision: self.draft.content_revision(),
            },
        );
        self.send_issue = None;
        self.error.clear();
        self.working = true;
        if !self.ctl.submit(self.selected.clone(), msg) {
            self.receive(Event::SyncError(
                "发送服务已停止，草稿已保留。".into(),
                true,
            ));
        }
    }
    fn close(&mut self) {
        self.login.sender.take();
        self.media = composer::State::default();
        self.state = State::Stopping;
        self.detail = "正在关闭执行器".into();
        self.ctl.close()
    }
}

// Keep the same keyboard target and hit area as the pointer enters and leaves a row.
fn more_button(key: String, title: &str, active: bool, visible: bool) -> El {
    let mut button = row()
        .key(key)
        .role("button")
        .label(format!("{title} · 更多操作"))
        .help("更多操作")
        .has_popup(rune::HasPopup::Menu)
        .expanded(active)
        .focusable(true)
        .cursor(rune::Cursor::Pointer)
        .size(CONTROL_SMALL, CONTROL_SMALL)
        .center()
        .gap(2.)
        .radius(RADIUS_ROW)
        .hover(c(COLOR_HOVER));
    if visible {
        for _ in 0..3 {
            button = button.child(el().size(3., 3.).radius(1.5).fill(c(SUB)));
        }
    }
    button
}

fn sidebar(s: &Desktop, scale: f32, width: f32) -> El {
    let summary = overview::Summary::new(s);
    let mut list = col().w_full().gap(CHAT_GROUP_GAP);
    for group in &s.groups {
        if s.archive.showing && group.archived_sessions.is_empty() {
            continue;
        }
        let title = agent_title(&s.groups, group);
        let id = agent_id(group).to_owned();
        let section_key = format!("host:{id}");
        let folded = !s.archive.showing && s.folders.folded.contains(&section_key);
        let current_project = s.projects.current_project(&id);
        let selected_host = s.host.as_ref().is_some_and(|p| p.id.as_ref() == id)
            || folded
                && (current_project.is_some()
                    || s.in_chat() && group.sessions.iter().any(|row| row.id == s.selected));
        let open_id = id.clone();
        let mut host = row()
            .role("button")
            .focusable(true)
            .cursor(rune::Cursor::Pointer)
            .h(CONTROL_NORMAL)
            .min_w(0.)
            .grow(1.)
            .pr(SPACE_XS)
            .items_center();
        if s.archive.showing {
            host = host
                .key(format!("host-{id}"))
                .pl(SPACE_SM)
                .label(format!("查看主机状态 · {title}"))
                .on_press(move |s: &mut Desktop, tx: &mut Tx| {
                    s.navigate(Destination::Host(open_id.clone()), tx)
                });
        } else {
            let hint = format!("{}主机 · {title}", if folded { "展开" } else { "收起" });
            host = host
                .key(format!("host-fold-{id}"))
                .expanded(!folded)
                .label(&hint)
                .help(hint)
                .child(folders::arrow(!folded))
                .on_press(move |s: &mut Desktop| s.folders.toggle_section(&section_key));
        }
        host = host
            .child(icon(if group.local { &MONITOR } else { &LAPTOP }, CONTROL_ICON).color(c(SUB)))
            .child(el().w(SPACE_SM))
            .child(
                label(&group.agent, TYPE_UI, WEIGHT_GROUP, INK)
                    .help_when_truncated(&title)
                    .label(&title)
                    .min_w(0.)
                    .shrink()
                    .max_lines(1),
            );
        if !group.local
            && let Some((_, tag)) = title.rsplit_once(" · ")
        {
            host = host.child(el().w(SPACE_XS)).child(
                label(tag, TYPE_NOTE, WEIGHT_NOTE, QUIET)
                    .max_w(46.)
                    .max_lines(1),
            );
        }
        if group.local && (s.archive.showing || width >= 190.) {
            host = host
                .child(el().w(SPACE_XS))
                .child(label("本机", TYPE_NOTE, WEIGHT_NOTE, QUIET));
        }
        if folded {
            host = summary
                .host(&id)
                .decorate(host.child(space()), &format!("host-{id}"));
        }
        let grouped = !s.archive.showing && group.outline.is_some();
        let header = folders::host_row(s, group, &title, host, selected_host);
        let header = if grouped {
            folders::drop_host(s, group, header)
        } else {
            header
        };
        let mut section = col().w_full().child(header);
        if folded {
            list = list.child(section);
            continue;
        }
        let current = current_project.or_else(|| s.in_chat().then_some(s.selected.as_str()));
        for entry in folders::rows(group, s.archive.showing, &s.folders.folded, current) {
            let session = match entry.kind {
                folders::Row::Folder(folder) => {
                    section = section.child(folders::folder_row(
                        s,
                        group,
                        folder,
                        &entry,
                        width,
                        summary.folder(&id, &folder.id),
                    ));
                    continue;
                }
                folders::Row::Files(project) => {
                    section = projects::append_files(s, group, width, section, project);
                    continue;
                }
                folders::Row::Session(session) => session,
            };
            let chosen = s.in_chat() && session.id == s.selected;
            let id = session.id.clone();
            let has_draft = s
                .drafts
                .get(&id)
                .is_some_and(|d| !d.edit.text.trim().is_empty() || d.media.inserting());
            let pinned = !grouped && session.pin_order > 0;
            let indent = folders::indent(entry.depth, width);
            let flags = summary.session(&id);
            let name = label(
                &session.name,
                TYPE_UI,
                if chosen || flags.unread {
                    WEIGHT_SELECTED
                } else {
                    WEIGHT_UI
                },
                if chosen || flags.unread { INK } else { SUB },
            )
            .help_when_truncated(&session.name)
            .min_w(0.)
            .max_lines(1);
            let name = if pinned {
                row()
                    .grow(1.)
                    .min_w(0.)
                    .items_center()
                    .gap(SPACE_XS)
                    .child(name.shrink())
                    .child(
                        icon(session_editor::pin_icon(), TYPE_NOTE)
                            .key(format!("session-pin-{id}"))
                            .color(c(SUB))
                            .help("已置顶"),
                    )
            } else {
                name.grow(1.)
            };
            let mut item = row()
                .key(format!("item-{id}"))
                .role("button")
                .focusable(true)
                .label(format!(
                    "{} · {}{}{}{}",
                    title,
                    session.name,
                    if pinned { "，已置顶" } else { "" },
                    if has_draft { "，有草稿" } else { "" },
                    if session.paused {
                        "，已暂停"
                    } else if !group.ready {
                        "，离线"
                    } else if session.busy || session.pending {
                        "，忙"
                    } else {
                        "，空闲"
                    }
                ))
                .min_w(0.)
                .h(CHAT_NAV_HEIGHT)
                .items_center()
                .pl(folders::ICON_INSET + indent)
                .pr(SPACE_XS)
                .gap(
                    if width - indent < 180.
                        && (session.busy || session.pending || session.waiting > 0)
                    {
                        SPACE_XS
                    } else {
                        SPACE_SM
                    },
                )
                .radius(RADIUS_ROW)
                .child(session_editor::glyph(
                    s,
                    &session.icon,
                    if chosen { INK } else { SUB },
                ))
                .child(name);
            if has_draft {
                let compact = width - indent < 200.
                    && (pinned || session.paused || !group.ready || session.waiting > 0);
                let marker = if compact {
                    el().size(6., 6.).radius(3.).fill(c(SUB)).help("有草稿")
                } else {
                    label("草稿", TYPE_NOTE, WEIGHT_NOTE, SUB)
                };
                item = item.child(marker.key(format!("has-draft-{id}")));
            }
            if session.paused || !group.ready || session.waiting > 0 {
                let mut tag = if session.paused {
                    "暂停".to_string()
                } else if !group.ready {
                    "离线".to_string()
                } else {
                    "排队".to_string()
                };
                if session.waiting > 0 {
                    tag.push_str(&format!(" {}", session.waiting));
                }
                item = item.child(
                    label(&tag, TYPE_NOTE, WEIGHT_NOTE, SUB)
                        .min_w(0.)
                        .shrink()
                        .max_lines(1)
                        .help_when_truncated(&tag),
                );
            }
            item = flags.decorate(item, &format!("session-{id}"));
            let item = item.on_press(move |s: &mut Desktop, tx: &mut Tx| {
                s.navigate(Destination::Session(id.clone()), tx)
            });
            let item = if grouped {
                folders::draggable(group, &session.id, &session.name, item)
            } else {
                item
            };
            let row = archive_ui::session_row(s, group, session, item, chosen);
            section = section.child(if grouped {
                folders::drop_row(s, group, &session.id, false, indent, row)
            } else {
                row
            });
        }
        if !s.archive.showing && !group.outline.as_ref().is_some_and(|o| o.project_groups) {
            // Legacy servers only supply directory roots.
            for project in &group.projects {
                section = projects::append_files(s, group, width, section, project);
            }
        }
        list = list.child(section);
    }
    if s.archive.showing && archive_ui::count(s) == 0 {
        list = list.child(
            label("暂无已归档的会话", TYPE_UI, WEIGHT_UI, QUIET)
                .key("archive-empty")
                .px(SPACE_SM)
                .wrap(),
        );
    }
    let mut rail = col()
        .key("sidebar")
        .w(width)
        .h_full()
        .px(CHAT_NAV_INSET)
        .pb(SPACE_SM)
        .gap(SPACE_SM)
        .fill(c(SIDEBAR))
        .child(
            row()
                .key("brand")
                .items_center()
                .px(SPACE_SM)
                .gap(BRAND_GAP)
                .h(CHAT_HEADER)
                .child(s.logo.view(SPACE_XXL, scale).key("brand-mark"))
                .child(s.logo.wordmark()),
        );
    if s.login.name().is_some() {
        rail = rail.child(overview::bar(s, &summary, width));
    }
    if s.archive.showing {
        rail = rail.child(row().w_full().child(archive_ui::navigation(s, true)));
    }
    let rail = rail.child(
        col()
            .key(if s.archive.showing {
                "archived-list"
            } else {
                "list"
            })
            .w_full()
            .grow(1.)
            .min_h(0.)
            .scroll(ScrollSpec {
                stick_bottom: false,
            })
            .child(list),
    );
    let rail = if let Some(status) = projects::status(s) {
        rail.child(status)
    } else {
        rail
    };
    rail.child(archive_ui::footer(s))
}
// A single in-app tooltip style for the caption, toolbar and model picker.
// Rune handles pointer rest, focus, screen-edge clamping and reduced motion.
fn help_look() -> rune::HelpLook {
    rune::HelpLook::system(true)
        .fill(c(COLOR_TIP))
        .ink(c(WHITE))
        .ring(0., c(COLOR_TIP))
        .font(font(TYPE_NOTE, WEIGHT_NOTE))
        .radius(RADIUS_FIELD)
        .padding(10., 5.)
        .max_width(Some(260.))
        .gap(6.)
        .margin(SPACE_SM)
        .delay(0.42)
        .skip_delay(0.22)
        .on_focus(true)
        .fade(0.10, 0.06, 0.98)
        .keycaps(
            c(WHITE).alpha(0.14),
            c(WHITE),
            font(TYPE_NOTE, WEIGHT_NOTE),
            false,
        )
        .keycap_shape(17., 5., 4., 3., SPACE_SM)
        .shadows([rune::Shadow::core_animation(
            0.,
            2.,
            4.,
            Color::BLACK.alpha(0.16),
        )])
}

fn composer_tools(s: &Desktop, ready: bool) -> El {
    if let Some(stage) = s.sending {
        let caption = match stage {
            Delivery::Sending => "发送中".to_owned(),
            Delivery::Uploading(None) => "上传中".to_owned(),
            Delivery::Uploading(Some(n)) => format!("上传 {n}%"),
            Delivery::Confirming => "等待确认".to_owned(),
        };
        let send = row()
            .key("send-progress")
            .role("button")
            .aria_disabled(true)
            // Keep the stage accessible without resizing the composer.
            .label(caption)
            .center()
            .size(CONTROL_SMALL, CONTROL_SMALL)
            .radius(CONTROL_SMALL / 2.)
            .fill(c(ACTION))
            .child(spinner(CHAT_TOOL_ICON, COLOR_INVERSE).key("send-spinner"));
        return composer::tools(s, send);
    }
    let send = row()
        .role("button")
        .size(CONTROL_SMALL, CONTROL_SMALL)
        .center()
        .radius(CONTROL_SMALL / 2.)
        .fill(c(if ready { ACTION } else { COLOR_SUBTLE }))
        .child(icon(&SEND, CHAT_TOOL_ICON).color(c(if ready {
            COLOR_INVERSE
        } else {
            COLOR_SOFT_ICON
        })));
    let send = if ready {
        send.key("send")
            .label("发送")
            .help("发送")
            .help_keys(["Enter"])
            .focusable(true)
            .cursor(rune::Cursor::Pointer)
            .hover(c(COLOR_ACTION_HOVER))
            .on_press(|s: &mut Desktop| s.send())
    } else {
        let why = if s.working {
            "请等待当前任务结束"
        } else if s.draft.text.trim().is_empty() {
            "输入消息后即可发送"
        } else {
            "暂不可发送"
        };
        send.key("send-disabled")
            .aria_disabled(true)
            .label(why)
            .help(why)
    };
    composer::tools(s, send)
}

// The primary chat and the underlying conversation share message styling.
fn dated_message(key: String, body: El, at: &MessageTime, mine: bool) -> El {
    stamped_message(key, body, at.label(), mine)
}

fn stamped_message(key: String, body: El, stamp: Option<&str>, mine: bool) -> El {
    let Some(stamp) = stamp else {
        return body.key(key);
    };
    let mut line = row().w_full();
    if mine {
        line = line.child(space());
    }
    let line = line.child(
        label(stamp, TYPE_NOTE, WEIGHT_NOTE, QUIET)
            .key(format!("{key}-time"))
            .max_lines(1),
    );
    col()
        .w_full()
        .gap(SPACE_XS)
        .child(body.key(key))
        .child(line)
}

fn message_text(value: impl Into<String>) -> El {
    label(value, TYPE_BODY, WEIGHT_BODY, INK)
        .wrap()
        .selectable(true)
        .selection_color(c(COLOR_SELECTION))
}

fn user_bubble(content: El) -> El {
    // Leave the same usable line width as the editor. Short messages still
    // shrink to their contents and align with the right edge of the column.
    let inset = 2. * (CHAT_COMPOSER_PAD_X + SPACE_SM - CHAT_BUBBLE_PAD_X);
    row().w_full().pl(inset.max(0.)).child(space()).child(
        col()
            .max_w(CHAT_COLUMN)
            .min_w(0.)
            .shrink()
            .radius(CHAT_USER_RADIUS)
            .px(CHAT_BUBBLE_PAD_X)
            .py(CHAT_BUBBLE_PAD_Y)
            .fill(c(CHAT_USER_FILL))
            .child(content),
    )
}

fn incoming_message(key: String, value: &str, at: &MessageTime) -> El {
    dated_message(key, user_bubble(message_text(value)), at, true)
}

fn assistant_message(key: String, value: &str, at: &MessageTime) -> El {
    let body = markdown::reply(&key, value);
    dated_message(key, body, at, false)
}

fn compose(s: &Desktop, height: f32) -> El {
    let ready = s.can_send();
    let edit_session = s.selected.clone();
    let submit_session = s.selected.clone();
    let field = text_input(&s.draft, font(TYPE_BODY, WEIGHT_BODY))
        .selection_color(c(COLOR_SELECTION))
        .caret_color(c(INK))
        .key(format!("draft-{}", s.selected))
        .w_full()
        .min_h(LEADING_BODY)
        .color(c(INK))
        .label("输入消息，按 Enter 发送，Shift + Enter 换行")
        .placeholder(
            if s.control.as_ref().is_some_and(|c| c.paused) {
                "会话已暂停，发送后将排队"
            } else if s.pending && s.control.is_some() {
                "输入下一条消息，发送后排队"
            } else if s.pending {
                "可以先写下一条消息"
            } else {
                "输入消息…"
            },
            c(QUIET),
        )
        .wrap()
        .on_edit(move |s: &mut Desktop| s.edit_for(&edit_session))
        .on_submit(move |s: &mut Desktop, _| {
            if s.selected == submit_session {
                s.send();
            }
        });
    let mut form = col().key("compose").w_full().gap(SPACE_SM);
    let hint = if s.state == State::Reconnecting && s.send_issue.is_none() {
        Some((&s.detail[..], SUB))
    } else if !s.error.is_empty() {
        Some((&s.error[..], DANGER))
    } else if let Some(issue) = &s.send_issue {
        Some((issue.as_str(), DANGER))
    } else if matches!(s.state, State::Offline | State::Stopping) {
        Some((&s.detail[..], SUB))
    } else if s.selected.is_empty() {
        Some(("正在获取会话列表…", SUB))
    } else if locate(&s.groups, &s.selected).is_none() {
        Some(("会话暂不可用，草稿已保留。", DANGER))
    } else if s.binding.is_none() {
        Some(("正在同步会话…", SUB))
    } else if s.state == State::Setup
        && locate(&s.groups, &s.selected).is_some_and(|(g, _)| g.local)
    {
        Some((&s.detail[..], SUB))
    } else if locate(&s.groups, &s.selected).is_some_and(|(g, _)| !g.ready) {
        Some(("会话离线。可以查看记录或编辑草稿，重新上线后再发送。", SUB))
    } else if s.too_long() {
        Some(("这条消息超过 8000 字，请拆分发送。", DANGER))
    } else if !s.stored {
        Some(("本次记录未能保存", DANGER))
    } else {
        None
    };
    if let Some((msg, color)) = hint {
        form = form.child(label(msg, TYPE_UI, WEIGHT_UI, color).wrap().w_full())
    }
    if let Some(activity) = activity_ui::bar(s, height) {
        form = form.child(activity);
    }
    let has_panel = s.has_drawer();
    let grip = has_panel && !s.transcript.open;
    let mut input = col().w_full();
    if grip {
        input = input.child(transcript_ui::grip(s));
    }
    form = form.child(
        col()
            .key("editor")
            .w_full()
            .min_h(CHAT_COMPOSER_MIN)
            .px(CHAT_COMPOSER_PAD_X)
            .pt(if grip {
                0.
            } else if has_panel {
                18.
            } else {
                SPACE_MD
            })
            .pb(CHAT_COMPOSER_PAD_Y)
            .gap(CHAT_COMPOSER_GAP)
            .radius(CHAT_INPUT_RADIUS)
            .border(CONTROL_STROKE, c(CHAT_INPUT_BORDER))
            .fill(c(WHITE))
            .shadow(1., 4., Color::BLACK.alpha(0.045))
            .child(
                input.child(
                    col()
                        .key("field-area")
                        .w_full()
                        .px(SPACE_SM)
                        .max_h(LEADING_BODY + CHAT_COMPOSER_MAX - CHAT_COMPOSER_MIN)
                        .scroll(ScrollSpec {
                            stick_bottom: false,
                        })
                        .child(composer::field(s, field)),
                ),
            )
            .child(composer_tools(s, ready)),
    );
    form
}

fn chat(s: &Desktop, scale: f32, height: f32) -> El {
    let mut content = col()
        .key("history")
        .w_full()
        .gap(CHAT_TURN_GAP)
        .py(SPACE_SM);
    for (i, turn) in s.turns.iter().enumerate() {
        let mut pair = col()
            .w_full()
            .gap(CHAT_PAIR_GAP)
            .child(composer::incoming(s, i, turn));
        if !turn.answer.is_empty() && turn.state != "cancelled" {
            let key = format!("reply-{i}");
            let reply = if turn.state == "completed" {
                if turn.reply_files.is_empty() {
                    assistant_message(key, &turn.answer, &turn.answered_at)
                } else {
                    let body = reply_files::body(s, &key, turn);
                    dated_message(key, body, &turn.answered_at, false)
                }
            } else {
                // Keep diagnostics literal, including paths, punctuation and stack traces.
                let color = if turn.state == "failed" {
                    DANGER
                } else {
                    COLOR_READING
                };
                let body = text(turn.answer.clone())
                    .color(c(color))
                    .font(TextStyle::new(CHAT_REPLY_SIZE, CHAT_REPLY_WEIGHT).lh(CHAT_REPLY_LEADING))
                    .w_full()
                    .wrap()
                    .selectable(true)
                    .selection_color(c(COLOR_SELECTION));
                dated_message(key, body, &turn.answered_at, false)
            };
            pair = pair.child(overview::observe(reply, turn));
        }
        content = content.child(pair);
        if turn.context_after {
            content = content.child(context_ui::divider(i));
        }
    }
    let history = if s.turns.is_empty() {
        col()
            .key("empty")
            .w_full()
            .grow(1.)
            .min_h(0.)
            .center()
            .gap(SPACE_MD)
            .child(s.logo.view(SPACE_SECTION, scale))
            .child(label(
                if s.archived() {
                    "暂无消息"
                } else {
                    "开始新对话"
                },
                TYPE_TITLE,
                WEIGHT_TITLE,
                INK,
            ))
    } else {
        col()
            .key(format!("turns-{}", s.selected))
            .grow(1.)
            .min_h(0.)
            .w_full()
            .scroll(ScrollSpec { stick_bottom: true })
            .child(content)
    };
    let form = if s.archived() {
        archive_ui::read_only(s)
    } else {
        compose(s, height)
    };
    let mut stack = col()
        .w_full()
        .max_w(CHAT_COLUMN)
        .grow(1.)
        .min_h(0.)
        .gap(SPACE_SM)
        .child(history);
    if s.transcript.open && s.has_drawer() {
        stack = stack.child(transcript_ui::drawer(s));
    }
    col()
        .key("messages")
        .w_full()
        .grow(1.)
        .min_h(0.)
        .px(CHAT_GUTTER)
        .pt(SPACE_SM)
        .pb(SPACE_MD)
        .items_center()
        .child(stack.child(form))
}
fn titlebar(s: &Desktop) -> El {
    let (action, glyph) = if s.sidebar_collapsed {
        ("展开侧边栏", &EXPAND_SIDEBAR)
    } else {
        ("收起侧边栏", &COLLAPSE_SIDEBAR)
    };
    // Keep the control above the brand, outside the removable navigation tree.
    let toggle = row()
        .key("toggle-sidebar")
        .role("button")
        .label(action)
        .help(action)
        .help_side(rune::Side::Bottom)
        .focusable(true)
        .no_window_drag()
        .modal_exempt(s.menu.is_some())
        .cursor(rune::Cursor::Pointer)
        .size(CONTROL_SMALL, CONTROL_SMALL)
        .center()
        .radius(RADIUS_ROW)
        .fill(c(SIDEBAR))
        .hover(c(COLOR_HOVER))
        .child(icon(glyph, CHAT_CAPTION_ICON).color(c(COLOR_SOFT_ICON)))
        .on_press(caption::toggle_sidebar);
    let toggle = if s.sidebar_collapsed && s.overview.has_updates() {
        toggle.label("展开侧边栏，有会话待查看").child(
            el().key("overview-collapsed-mark")
                .pin(Some(4.), Some(3.), None, None)
                .size(6., 6.)
                .radius(3.)
                .fill(c(INK)),
        )
    } else {
        toggle
    };

    // Leave the rest of the caption native for drag, maximize and snapping.
    row()
        .key("caption")
        .w_full()
        .h(TITLEBAR_HEIGHT)
        .fill(c(SIDEBAR))
        .window_drag()
        .items_center()
        .pl(CHAT_CAPTION_INSET)
        .child(toggle)
        .child(caption::bar(s))
}

const SESSION_TITLE_MIN: f32 = 40.;

fn session_identity(s: &Desktop, agent_min: f32) -> El {
    let selected = locate(&s.groups, &s.selected);
    let mut identity = row()
        .key("session-identity")
        .grow(1.)
        .min_w(0.)
        .items_center()
        .gap(SPACE_XS);
    if let Some((group, _)) = selected {
        // Keep the distinguishing suffix on same-name agents and long host names.
        let agent = agent_title(&s.groups, group);
        let natural = rune::text::advance(&agent, font(TYPE_UI, WEIGHT_UI));
        identity = identity.child(
            label(&agent, TYPE_UI, WEIGHT_UI, SUB)
                .key("header-agent")
                .help_when_truncated(&agent)
                .max_w(SIDEBAR_WIDTH)
                .min_w(natural.min(agent_min))
                .max_lines(1)
                .elide_middle()
                .shrink_by(20.),
        );
    }
    if let Some(notice) = queue_ui::connection(s, selected.map(|(group, _)| group)) {
        identity = identity.child(
            label(notice, TYPE_NOTE, WEIGHT_CONTROL, SUB)
                .key("header-connection")
                .max_lines(1),
        );
    }
    let title = if let Some((_, session)) = selected {
        identity = identity
            .child(label("/", TYPE_UI, WEIGHT_UI, QUIET))
            .child(session_editor::glyph(s, &session.icon, SUB));
        &session.name
    } else {
        &s.heading
    };
    // Short session names should stay whole, with the pencil immediately after them.
    let natural = rune::text::advance(title, font(TYPE_TITLE, WEIGHT_TITLE));
    identity = identity.child(
        label(title, TYPE_TITLE, WEIGHT_TITLE, INK)
            .key("header-session")
            .help_when_truncated(title)
            .min_w(natural.ceil().min(SESSION_TITLE_MIN))
            .max_lines(1)
            .shrink(),
    );
    if session_editor::available(s) {
        identity = identity.child(session_editor::trigger());
    }
    if s.sidebar_collapsed
        && let Some((_, session)) = selected
    {
        let waiting = s
            .control
            .as_ref()
            .map_or(session.waiting, |c| c.waiting_calls.len());
        if waiting > 0 {
            identity = identity.child(
                label(format!("排队 {waiting}"), TYPE_NOTE, WEIGHT_NOTE, SUB)
                    .key("header-waiting")
                    .max_lines(1),
            );
        }
    }
    identity
}

fn view(s: &Desktop, cx: &mut Cx<Desktop>) -> El {
    cx.focus_ring(CONTROL_RING, 1., c(COLOR_FOCUS));
    cx.help_look(help_look());
    // A separate root keeps every workspace control, modal, shortcut and
    // accessibility node out of the tree until the server grants owner access.
    if !s.ctl.authorized() {
        return login::view(s, cx);
    }
    overview::focus(s, cx.window_focused());
    let scale = cx.env().scale;
    let window_width = cx.window_size().0;
    let width = s.sidebar_size.visible(window_width);
    let main_width = window_width - if s.sidebar_collapsed { 0. } else { width };
    let top = row().key("top").h(CHAT_HEADER).w_full().items_center();
    let header = if let Some(thread) = s.direct.current() {
        direct::header(thread, top)
    } else if let Some(page) = &s.host {
        host_ui::header(s, page, top)
    } else if s.settings {
        let (status, color) = s.badge();
        top.px(CHAT_GUTTER)
            .gap(SPACE_SM)
            .child(label("本机设置", TYPE_TITLE, WEIGHT_TITLE, INK))
            .child(space())
            .child(el().size(7., 7.).radius(4.).fill(c(
                if matches!(s.state, State::Ready | State::Busy) {
                    COLOR_ACTIVE
                } else {
                    color
                },
            )))
            .child(label(status, TYPE_NOTE, WEIGHT_NOTE, color))
    } else {
        let compact = main_width < 608.;
        let gutter = if compact { SPACE_MD } else { CHAT_GUTTER };
        let gap = if compact { SPACE_XS } else { SPACE_SM };
        let top = top.gap(gap);
        let bar = if let Some(file) = &s.projects.file {
            file.header(top, main_width)
        } else {
            let agent_min = if compact { 44. } else { 72. };
            // In addition to the two names, reserve space for the offline label,
            // slash, session icon, edit button and gaps, even for very long models.
            let identity_min = agent_min + SESSION_TITLE_MIN + 96.;
            let actions_width = main_width - 2. * gutter - gap - identity_min;
            top.label(&s.heading)
                .child(session_identity(s, agent_min))
                .child(if s.archived() {
                    label("已归档", TYPE_NOTE, WEIGHT_NOTE, SUB).key("header-archive")
                } else {
                    queue_ui::actions(s, compact, scale).max_w(actions_width)
                })
        };
        col()
            .w_full()
            .px(gutter)
            .child(bar)
            .child(line().key("header-divider"))
    };
    let mut content = row().w_full().min_h(0.).grow(1.).fill(c(SIDEBAR));
    if !s.sidebar_collapsed {
        content = content.child(sidebar(s, scale, width));
    }
    let body = col()
        .key("main-panel")
        .fill(c(WHITE))
        .corners([
            if s.sidebar_collapsed { 0. } else { RADIUS_SOFT },
            0.,
            0.,
            0.,
        ])
        .grow(1.)
        .min_w(0.)
        .h_full()
        .child(header)
        .child(if let Some(thread) = s.direct.current() {
            direct::body(s, thread, cx.window_focused())
        } else if let Some(page) = &s.host {
            host_ui::page(page, main_width, cx.window_size().1, scale)
        } else if s.settings {
            settings(s)
        } else if let Some(file) = &s.projects.file {
            file.body(cx.window_size().1)
        } else {
            chat(s, scale, cx.window_size().1)
        });
    content = content.child(body);
    if !s.sidebar_collapsed {
        content = content.child(sidebar_size::handle(width, window_width));
    }
    let root = col()
        .key("root")
        .w_full()
        .h_full()
        .fill(c(WHITE))
        .child(titlebar(s))
        .child(content);
    let root = if s.sidebar_collapsed
        && let Some(status) = projects::status(s)
    {
        root.child(
            status
                .w(232.)
                .pin(None, None, Some(SPACE_MD), Some(SPACE_MD))
                .border(CONTROL_STROKE, c(LINE)),
        )
    } else {
        root
    };
    if s.overview.open {
        return root.child(overview::panel(s, cx.window_size().1));
    }
    if s.departure.is_some() {
        return root.child(local_ui::prompt(s));
    }
    if let Some(dialog) = direct::dialog(s) {
        return root.child(dialog);
    }
    if s.in_chat()
        && let Some(viewer) = reply_files::dialog(s, cx.window_size())
    {
        return root.child(viewer);
    }
    if let Some(edit) = &s.appearance {
        return root.child(session_editor::panel(s, edit));
    }
    if let Some(confirmation) = &s.context {
        return root.child(context_ui::prompt(confirmation));
    }
    if s.in_chat()
        && let Some(edit) = &s.editor
    {
        return root.child(execution_ui::panel(s, edit));
    }
    if s.in_chat() && s.usage_open {
        return root.child(context_ui::panel(s));
    }
    if let Some(overlay) = projects::dialog(s, cx.window_size()) {
        return root.child(overlay);
    }
    if let Some(overlay) = folders::overlay(s) {
        return root.child(overlay);
    }
    if let Some(request) = &s.archive.menu {
        return root.child(archive_ui::menu(s, request));
    }
    if let Some(menu) = s.menu {
        return root.child(caption::panel(s, menu));
    }
    if s.direct.current().is_some() {
        root
    } else if s.host.is_some() || s.projects.file.is_some() {
        local_ui::escape_to_chat(root)
    } else if s.transcript.open {
        transcript_ui::escape(s, root)
    } else {
        activity_ui::escape(s, root)
    }
}

fn icon_id(dark_taskbar: bool) -> usize {
    // Use the higher luminance 42C palette against a dark taskbar.
    if dark_taskbar { 2 } else { 1 }
}
fn set_icon(window: &rune::WindowHandle, dark_taskbar: bool) {
    use windows_sys::Win32::{
        System::LibraryLoader::GetModuleHandleW,
        UI::{HiDpi::*, WindowsAndMessaging::*},
    };
    let _ = window.with_raw_handle(|raw| {
        if let rune::raw_window_handle::RawWindowHandle::Win32(w) = raw.as_raw() {
            // The handle is borrowed on the window thread. The module owns LR_SHARED icons.
            unsafe {
                let hwnd = w.hwnd.get() as _;
                let h = GetModuleHandleW(std::ptr::null());
                let dpi = GetDpiForWindow(hwnd);
                for (kind, size) in [(ICON_SMALL, SM_CXSMICON), (ICON_BIG, SM_CXICON)] {
                    let px = GetSystemMetricsForDpi(size, dpi);
                    let icon = LoadImageW(
                        h,
                        icon_id(dark_taskbar) as *const u16,
                        IMAGE_ICON,
                        px,
                        px,
                        LR_SHARED,
                    );
                    if !icon.is_null() {
                        SendMessageW(hwnd, WM_SETICON, kind as usize, icon as isize);
                    }
                }
            }
        }
    });
}

fn tray_icon(dark: bool) -> Result<TrayIcon> {
    // Supply full-colour representations. Template tinting would discard all RGB.
    let mut icon = TrayIcon::from_png(if dark {
        include_bytes!("../../../assets/rewire-dark.png")
    } else {
        LOGO
    })
    .map_err(|e| anyhow!("托盘图标加载失败 {e:?}"))?;
    let variants = if dark {
        [
            include_bytes!("../../../assets/tray-dark-16.png").as_slice(),
            include_bytes!("../../../assets/tray-dark-20.png"),
            include_bytes!("../../../assets/tray-dark-24.png"),
            include_bytes!("../../../assets/tray-dark-32.png"),
            include_bytes!("../../../assets/tray-dark-48.png"),
        ]
    } else {
        [
            include_bytes!("../../../assets/tray-16.png").as_slice(),
            include_bytes!("../../../assets/tray-20.png"),
            include_bytes!("../../../assets/tray-24.png"),
            include_bytes!("../../../assets/tray-32.png"),
            include_bytes!("../../../assets/tray-48.png"),
        ]
    };
    for bytes in variants {
        icon = icon.with_representation(
            TrayIcon::from_png(bytes).map_err(|e| anyhow!("托盘图标加载失败 {e:?}"))?,
        );
    }
    Ok(icon)
}

pub fn run(cfg: Config, machine: String, mut owner: Instance, background: bool) -> Result<()> {
    let (ctl, rx) = Control::new(cfg.clone(), !background);
    if !crate::replies::register(&cfg.workspace) {
        ctl.replies.stop();
    }
    let icon = TrayIcon::from_png(LOGO).map_err(|e| anyhow!("图标加载失败 {e:?}"))?;
    let current_window = Arc::new(Mutex::new(None));
    let created = current_window.clone();
    let spec = AppSpec::<Desktop> {
        min_size: Some((740., 535.)),
        poll: Some(|s, now, tx| {
            let brand = s.logo.poll(now, tx);
            if !s.ctl.authorized() {
                direct::poll(s, now, tx);
                s.files = Default::default();
                return s.login.poll(now, tx) || brand;
            }
            overview::poll(s, now, tx);
            let activity = activity_ui::poll(s, now, tx);
            let media = composer::poll(s, tx);
            let project = projects::poll(s, tx);
            let files = reply_files::poll(s, tx);
            session_editor::poll(s, tx) || project || activity || media || files || brand
        }),
        families: (FONT_UI, FONT_MONO),
        ..AppSpec::without_init("Rewire Agent", (940., 680.), view)
    };
    let mut initial = Desktop::init(cfg, ctl.clone(), icon.clone());
    if let Some(dir) = initial.cfg.workspace.parent() {
        initial.sidebar_size = sidebar_size::Width::load(dir);
        initial.folders = folders::State::load(dir);
    }
    let (account_tx, account_rx) = std::sync::mpsc::channel();
    initial.login.sender = Some(account_tx);
    let mut app = spec
        .with_state(initial)
        .keep_running()
        .titlebar(rune::Titlebar::new(TITLEBAR_HEIGHT))
        .color_scheme(rune::ColorScheme::Light)
        .on_window(move |window| {
            set_icon(window, rune::tray::taskbar_dark().unwrap_or(true));
            *created.lock().unwrap() = Some(window.clone());
        })
        .release_gpu_when_closed()
        .on_close_request(|s, _| s.close_request())
        .on_close(|s, _| {
            s.direct.hide();
            s.overview.hide();
            if let Some(page) = &mut s.host {
                page.data = None;
            }
            s.files = Default::default();
            s.projects.close_file();
            s.logo.stop();
            s.login.close_window();
            s.media.suspend();
            s.menu = None;
            s.show_transcript(false);
            s.guide.leave();
            s.activity.reset_headline();
            s.ctl.visible(false)
        });
    if background {
        app = app.windowless()
    }
    let handle = app.handle();
    let account_window = handle.clone();
    let chat_window = handle.clone();
    thread::Builder::new()
        .name("panel-login".into())
        .spawn(move || {
            crate::account::run(
                account_rx,
                move |attempt, result| {
                    account_window.update(move |s, tx| login::receive(s, tx, attempt, result));
                },
                move |attempt, query, reply| {
                    chat_window.update(move |s, tx| direct::receive(s, tx, attempt, query, reply));
                },
            );
        })?;
    let reply_window = handle.clone();
    let control = ctl.clone();
    rune_notify::on_click(move |click| {
        if control.closing() {
            return;
        }
        control.visible(true);
        reply_window.open();
        if let Some(id) = click.get("session").map(str::to_owned) {
            reply_window.update(move |s, tx| s.open_reply(&id, tx));
        }
    });
    let tray_handle = handle.clone();
    let tray_ctl = ctl.clone();
    let live_tray = Arc::new(std::sync::OnceLock::<std::sync::Weak<Tray>>::new());
    let tray_ref = live_tray.clone();
    let spec = TraySpec::new(
        "rewire.agent",
        "Rewire Agent",
        tray_icon(rune::tray::taskbar_dark().unwrap_or(true))?,
    )
    .tooltip("Rewire Agent")
    .menu(vec![
        TrayItem::action("open", "打开 Rewire"),
        TrayItem::action("settings", "代理设置"),
        TrayItem::Separator,
        TrayItem::action("exit", "退出代理"),
    ]);
    let tray = Tray::new(spec, move |event| match event {
        TrayEvent::ThemeChanged(dark) => {
            let current = current_window.clone();
            let tray = tray_ref.clone();
            tray_handle.update(move |_, _| {
                if let Some(handle) = tray.get().and_then(std::sync::Weak::upgrade)
                    && let Ok(icon) = tray_icon(dark)
                {
                    let _ = handle.set_icon(icon);
                }
                let window = current.lock().unwrap().clone();
                if let Some(window) = window {
                    set_icon(&window, dark);
                }
            });
        }
        TrayEvent::Activate { .. } => {
            tray_ctl.visible(true);
            tray_handle.open();
        }
        TrayEvent::Menu(id) if id == "exit" => tray_handle.update(|s, tx| {
            if s.ctl.authorized() {
                s.navigate(Destination::Exit, tx)
            } else {
                s.close()
            }
        }),
        TrayEvent::Menu(id) if id == "open" || id == "settings" => {
            tray_ctl.visible(true);
            if id == "settings" {
                tray_handle.update(|s, _| s.enter_settings());
            }
            tray_handle.open();
        }
        _ => {}
    })
    .map_err(|e| anyhow!("无法创建托盘图标 {e:?}"))?;
    let tray = Arc::new(tray);
    let _ = live_tray.set(Arc::downgrade(&tray));
    let events = handle.clone();
    let control = ctl.clone();
    // Keep the single-instance signals on the main thread through worker shutdown.
    let signals = owner.signals();
    thread::spawn(move || {
        while signals.wait_for_show() {
            control.visible(true);
            events.open();
        }
        control.close();
    });
    owner.started();
    ctl.start(
        machine,
        rx,
        Arc::new(move |event| {
            if matches!(event, Event::Stopped) {
                handle.quit()
            } else {
                handle.update(move |s, tx| {
                    if matches!(
                        event,
                        Event::Progress(_) | Event::Remote(..) | Event::Status(..)
                    ) {
                        tx.request_poll();
                    }
                    let saved = matches!(event, Event::Saved(_, None));
                    s.receive_directory(event, tx);
                    overview::reveal(s, tx);
                    if s.media.inserting() {
                        tx.request_poll();
                    }
                    if saved {
                        s.finish_departure(tx)
                    }
                })
            }
        }),
    );
    app.try_run().map_err(|e| anyhow!("{e}"))
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::wire::{Page, Session, View};

    #[test]
    fn shell_icons_follow_taskbar_theme_and_include_small_rasters() {
        assert_eq!(icon_id(false), 1);
        assert_eq!(icon_id(true), 2);
        let tray = tray_icon(false).unwrap();
        let dark = tray_icon(true).unwrap();
        assert!(!tray.template && !dark.template);
        assert_ne!(tray.rgba, dark.rgba);
        for icon in [&tray, &dark] {
            assert!(icon.bitmaps().all(|b| {
                b.rgba
                    .chunks_exact(4)
                    .any(|p| p[3] > 80 && p[2] > p[0].saturating_add(40))
            }));
        }
        let mut sizes: Vec<_> = tray
            .bitmaps()
            .map(|b| {
                assert_eq!(b.width, b.height);
                // At 16 px the thinnest strokes are entirely antialiased.
                let ink = b.rgba.chunks_exact(4).filter(|p| p[3] >= 150).count();
                assert!(ink >= (b.width * b.height / 10) as usize);
                assert_eq!(b.rgba[3], 0);
                b.width
            })
            .collect();
        sizes.sort_unstable();
        assert_eq!(sizes, [16, 20, 24, 32, 48, 128]);
    }

    pub(super) fn fixture() -> (Desktop, std::sync::mpsc::Receiver<Action>) {
        let cfg = Config {
            mcp: Default::default(),
            name: "本机A".into(),
            workspace: std::env::current_dir().unwrap(),
        };
        let (ctl, rx) = Control::new(cfg.clone(), true);
        let mut s = Desktop::init(cfg, ctl, TrayIcon::from_png(LOGO).unwrap());
        s.ctl.panel_access(true);
        assert!(matches!(rx.try_recv(), Ok(Action::Unlock)));
        s.state = State::Busy;
        (s, rx)
    }
    pub(super) fn update(id: Option<&str>, explicit: bool) -> Event {
        let mut groups = vec![Group {
            projects: vec![],
            project_binding: None,
            project_read: false,
            project_download: false,
            outline: None,
            agent: "本机A".into(),
            agent_version: Some(VERSION.into()),
            local: true,
            ready: true,
            create_binding: None,
            archived_sessions: vec![],
            sessions: vec![Session {
                key: None,
                icon: "chat".into(),
                appearance_version: Some(0),
                archive_binding: String::new(),
                pin_binding: String::new(),
                pin_order: 0,
                archived_at: None,
                paused: false,
                busy: false,
                waiting: 0,
                id: "a".into(),
                name: "开发".into(),
                main: true,
                pending: false,
            }],
        }];
        if id.is_some() {
            groups.push(Group {
                projects: vec![],
                project_binding: None,
                project_read: false,
                project_download: false,
                outline: None,
                agent: "远端B".into(),
                agent_version: Some("0.23.3".into()),
                local: false,
                ready: true,
                create_binding: Some("remote-b".into()),
                archived_sessions: vec![],
                sessions: vec![Session {
                    key: None,
                    icon: "chat".into(),
                    appearance_version: Some(0),
                    archive_binding: String::new(),
                    pin_binding: String::new(),
                    pin_order: 0,
                    archived_at: None,
                    paused: false,
                    busy: false,
                    waiting: 0,
                    id: "b".into(),
                    name: "开发".into(),
                    main: true,
                    pending: false,
                }],
            });
        }
        Event::Chat(
            Page {
                groups,
                view: id.map(|id| View {
                    activity_stream: None,
                    local_thread_id: None,
                    usage: None,
                    control: None,
                    id: id.into(),
                    binding: format!("binding/{id}"),
                    revision: "1".into(),
                    can_start_context: true,
                    turns: Some(vec![Turn {
                        reply_files: vec![],
                        request: None,
                        parts: vec![],
                        phase: String::new(),
                        at: MessageTime::from_seconds(1798105124),
                        answered_at: MessageTime::from_seconds(1798105212),
                        context_after: false,
                        id: format!("call-{id}"),
                        question: id.into(),
                        answer: format!("回答 {id}"),
                        state: "completed".into(),
                    }]),
                    pending: false,
                    stored: true,
                    execution: Some(execution_ui::sample()),
                }),
            },
            None,
            explicit,
        )
    }

    #[test]
    fn reply_click_uses_session_id_and_protects_drafts_and_settings() {
        use rune::{Env, Runtime};
        let (mut state, rx) = fixture();
        state.receive(update(Some("a"), true));
        state.draft = TextEdit::new("未发送的草稿");
        let mut rt = Runtime::new(state, view, (740., 535.), Env::new(true, 1.));
        rt.update(|s, tx| s.open_reply("missing", tx));
        assert_eq!(rt.state.selected, "a");
        assert!(rx.try_recv().is_err());
        rt.update(|s, tx| s.open_reply("b", tx));
        assert!(matches!(rx.try_recv(), Ok(Action::Open(id)) if id == "b"));
        assert_eq!(rt.state.drafts["a"].edit.text, "未发送的草稿");
        rt.update(|s, tx| {
            s.receive(update(Some("b"), true));
            s.enter_settings();
            s.name = TextEdit::new("未保存");
            s.open_reply("a", tx);
        });
        assert!(rt.state.settings && rt.state.dirty());
        assert_eq!(rt.state.departure, Some(Destination::Session("a".into())));
        assert!(rx.try_recv().is_err());
    }

    #[test]
    fn session_editor_clicks_are_bound_to_the_current_session() {
        use rune::{Env, Runtime};
        let (mut state, rx) = fixture();
        state.receive(update(Some("b"), true));
        state.draft = TextEdit::new("未发送的草稿");
        let mut rt = Runtime::new(state, view, (740., 535.), Env::new(true, 1.));
        rt.frame(0.);
        let click = |rt: &mut Runtime<Desktop>, key: &str| {
            let [x, y, w, h] = rt
                .elements()
                .iter()
                .find(|e| e.key.as_deref() == Some(key))
                .unwrap_or_else(|| panic!("missing {key}"))
                .rect;
            assert!(
                x >= 0. && y >= 0. && x + w <= 741. && y + h <= 536.,
                "{key} outside the window"
            );
            rt.pointer_move(x + w / 2., y + h / 2.);
            rt.pointer_down(x + w / 2., y + h / 2.);
            rt.pointer_up(x + w / 2., y + h / 2.);
            for _ in 0..120 {
                rt.frame(1. / 60.);
                if !rt.animating() {
                    break;
                }
            }
        };
        for key in [
            "session-options",
            "choose-model",
            "model-gpt-6.2-sol",
            "choose-effort",
            "effort-xhigh",
            "fast",
            "restore-options",
            "cancel-options",
        ] {
            click(&mut rt, key)
        }
        assert!(rx.try_recv().is_err());
        for key in [
            "session-options",
            "choose-model",
            "model-gpt-6.2-sol",
            "choose-effort",
            "effort-xhigh",
            "fast",
            "save-options",
        ] {
            click(&mut rt, key)
        }
        let Action::Configure {
            id,
            binding,
            serial,
            settings,
        } = rx.try_recv().unwrap()
        else {
            panic!("not configuration")
        };
        assert_eq!(
            (id.as_str(), binding.as_str(), serial),
            ("b", "binding/b", 0)
        );
        assert_eq!(
            (
                settings.model.as_str(),
                settings.effort.as_str(),
                settings.fast
            ),
            ("gpt-6.2-sol", "xhigh", true)
        );
        assert_eq!(rt.state.draft.text, "未发送的草稿");
        rt.state.receive(update(Some("b"), true));
        execution_ui::open(&mut rt.state);
        rt.state.receive(update(Some("a"), true));
        assert!(rt.state.editor.is_none());
        assert_eq!(
            rt.state.profile.as_ref().unwrap().current,
            crate::execution::Settings::default()
        );
        assert!(rx.try_recv().is_err());
    }

    #[test]
    fn mixed_caret_order_voice_and_dedup() {
        use crate::wire::Outgoing;
        let (mut s, rx) = fixture();
        s.receive(update(Some("a"), true));
        s.draft = TextEdit::new("前🙂中后");
        let mut wav = vec![0; 3244];
        wav[..44].copy_from_slice(&[
            82, 73, 70, 70, 164, 12, 0, 0, 87, 65, 86, 69, 102, 109, 116, 32, 16, 0, 0, 0, 1, 0, 1,
            0, 128, 62, 0, 0, 0, 125, 0, 0, 2, 0, 16, 0, 100, 97, 116, 97, 128, 12, 0, 0,
        ]);
        composer::insert(
            &mut s,
            "前🙂中".len(),
            "voice.wav".into(),
            wav.clone(),
            true,
        )
        .unwrap();
        composer::insert(
            &mut s,
            "前🙂".len(),
            "合同.wav".into(),
            vec![1, 2, 3],
            false,
        )
        .unwrap();
        let (t, v) = composer::payload(&s).unwrap();
        assert_eq!(t, "前🙂中后");
        assert!(
            matches!(&v[..],[Outgoing::Text{text:a},Outgoing::File{..},Outgoing::Text{text:b},Outgoing::Voice{..},Outgoing::Text{text:c}] if a=="前🙂" && b=="中" && c=="后")
        );
        s.select("b");
        assert_eq!(s.draft.pills().count(), 0);
        s.receive(update(Some("a"), true));
        assert_eq!(s.draft.pills().count(), 2);
        s.send();
        let Action::Send(_, msg) = rx.try_recv().unwrap() else {
            panic!()
        };
        let packet = serde_json::to_value(&msg).unwrap();
        assert_eq!(packet["parts"][1]["data"], "AQID");
        assert_eq!(packet["parts"][3]["kind"], "voice");
        s.receive(Event::SyncError("failed".into(), true));
        s.receive(update(Some("a"), true));
        s.send();
        assert!(matches!(rx.try_recv(),Ok(Action::Send(_,m)) if m.request==msg.request));
        s.receive(update(Some("a"), true));
        composer::insert(&mut s, 0, "other.wav".into(), wav.clone(), true).unwrap();
        composer::accepted(&mut s, &msg);
        assert_eq!(s.draft.pills().count(), 3);
        s.send();
        assert!(matches!(rx.try_recv(),Ok(Action::Send(_,m)) if m.request!=msg.request));
        s.receive(update(Some("a"), true));
        s.draft = TextEdit::new("");
        composer::insert(&mut s, 0, "only.wav".into(), wav, true).unwrap();
        assert!(s.can_send());
        let mut rt = rune::Runtime::new(s, view, (740., 535.), rune::Env::new(true, 1.5));
        rt.frame(0.);
        assert!(
            rt.elements()
                .iter()
                .any(|e| e.key.as_deref() == Some("send"))
        );
        rt.state.send();
        assert!(
            matches!(rx.try_recv(),Ok(Action::Send(_,m)) if m.text.is_empty() && m.parts.len()==1)
        );
    }

    #[test]
    fn voice_send_progress_is_immediate_and_deduplicates_after_lost_response() {
        use activity_tests::{press, rect, settle};
        let (mut state, rx) = fixture();
        state.receive(update(Some("a"), true));
        let mut wav = vec![0; 3244];
        wav[..44].copy_from_slice(&[
            82, 73, 70, 70, 164, 12, 0, 0, 87, 65, 86, 69, 102, 109, 116, 32, 16, 0, 0, 0, 1, 0, 1,
            0, 128, 62, 0, 0, 0, 125, 0, 0, 2, 0, 16, 0, 100, 97, 116, 97, 128, 12, 0, 0,
        ]);
        composer::insert(&mut state, 0, "only.wav".into(), wav, true).unwrap();
        let mut rt = rune::Runtime::new(state, view, (740., 535.), rune::Env::new(true, 1.5));
        settle(&mut rt);
        let original = rect(&rt, "send").unwrap();
        press(&mut rt, "send");
        assert_eq!(rect(&rt, "send-progress"), Some(original));
        let Action::Send(id, msg) = rx.try_recv().unwrap() else {
            panic!()
        };
        assert_eq!(id, "a");
        assert_eq!(rt.state.sending, Some(Delivery::Uploading(None)));
        assert!(
            rect(&rt, "send").is_none() && rect(&rt, "send-spinner").is_some() && rt.animating()
        );
        press(&mut rt, "send-progress");
        rt.state.send();
        assert!(rx.try_recv().is_err());
        rt.update(|s, _| {
            s.receive(update(Some("a"), false));
            s.receive(Event::Delivery("stale".into(), Delivery::Confirming));
        });
        assert_eq!(rt.state.sending, Some(Delivery::Uploading(None)));
        for (stage, label) in [
            (Delivery::Uploading(Some(37)), "上传 37%"),
            (Delivery::Confirming, "等待确认"),
        ] {
            rt.update(|s, _| s.receive(Event::Delivery(msg.request.clone(), stage)));
            rt.frame(1. / 60.);
            assert_eq!(rect(&rt, "send-progress"), Some(original));
            assert!(rect(&rt, "send-spinner").is_some() && rt.animating());
            assert!(
                rt.elements()
                    .iter()
                    .all(|e| e.text.as_deref() != Some(label))
            );
            assert!(
                rt.elements()
                    .iter()
                    .any(|e| e.label.as_deref() == Some(label))
            );
            assert!(!rt.state.can_send());
        }
        rt.update(|s, _| {
            s.receive(Event::SyncError("发送确认超时".into(), true));
            assert!(!s.can_send() && s.sending.is_none());
            s.receive(update(Some("a"), false));
        });
        settle(&mut rt);
        assert!(rect(&rt, "send").is_some() && rect(&rt, "send-progress").is_none());
        assert!(rt.state.send_issue.as_ref().unwrap().contains("草稿已保留"));
        assert_eq!(rt.state.draft.pills().count(), 1);
        assert!(rx.try_recv().is_err());
        let mut ack = update(Some("a"), false);
        if let Event::Chat(page, _, _) = &mut ack {
            page.view.as_mut().unwrap().turns.as_mut().unwrap()[0].request =
                Some(msg.request.clone());
        }
        rt.update(|s, _| s.receive(ack));
        assert!(
            rt.state.draft.text.is_empty()
                && rt.state.send_issue.is_none()
                && rt.state.sent.is_empty()
        );
        assert!(rx.try_recv().is_err());
    }

    #[test]
    fn failed_delivery_keeps_edits_and_never_leaves_a_stuck_sender() {
        let (mut s, rx) = fixture();
        s.receive(update(Some("b"), true));
        s.draft = TextEdit::new("待发送");
        s.send();
        assert_eq!(s.sending, Some(Delivery::Sending));
        let Action::Send(_, msg) = rx.try_recv().unwrap() else {
            panic!()
        };
        s.draft = TextEdit::new("保留后来输入的字");
        s.receive(Event::SyncError("发送确认超时".into(), true));
        let mut ack = update(Some("b"), false);
        if let Event::Chat(page, _, _) = &mut ack {
            page.view.as_mut().unwrap().turns.as_mut().unwrap()[0].request = Some(msg.request);
        }
        s.receive(ack);
        assert!(s.can_send() && s.sent.is_empty());
        assert_eq!(s.draft.text, "保留后来输入的字");
        drop(rx);
        s.send();
        assert!(!s.working && s.sending.is_none() && s.send_issue.is_some());
        assert_eq!(s.draft.text, "保留后来输入的字");
    }

    #[test]
    fn voice_history_hides_transient_phases_but_preserves_audio_replies_and_retry() {
        use activity_tests::{rect, settle};
        let (mut s, _rx) = fixture();
        s.receive(update(Some("a"), true));
        s.turns[0] = serde_json::from_value(serde_json::json!({
            "id":"voice-note", "at":1798105124, "question":"【语音】", "answer":"",
            "state":"queued", "phase":"transcribing",
            "parts":[{"kind":"voice","id":"note","name":"voice.wav","millis":3000}]
        }))
        .unwrap();
        let mut rt = rune::Runtime::new(s, view, (740., 535.), rune::Env::new(true, 1.5));
        settle(&mut rt);
        let initial = rect(&rt, "ask-0").unwrap();
        for phase in ["transcribing", "processing", "completed"] {
            rt.update(|s, _| s.turns[0].phase = phase.into());
            settle(&mut rt);
            assert!(rect(&rt, "media-note").is_some() && rect(&rt, "ask-0-time").is_some());
            assert_eq!(rect(&rt, "ask-0").unwrap()[3], initial[3]);
            assert!(rect(&rt, "reply-0").is_none() && rect(&rt, "speech-retry").is_none());
            assert!(rt.elements().iter().all(|e| {
                !e.text
                    .as_deref()
                    .is_some_and(|v| v.contains("正在转录") || v.contains("正在处理"))
            }));
        }
        rt.update(|s, _| {
            s.turns[0].phase = "retry".into();
            s.turns[0].state = "failed".into();
            s.turns[0].answer = "语音未完成，请重试。".into();
        });
        settle(&mut rt);
        assert!(rect(&rt, "speech-retry").is_some() && rect(&rt, "reply-0").is_some());
        rt.update(|s, _| s.turns[0].context_after = true);
        settle(&mut rt);
        assert!(rect(&rt, "speech-retry").is_none());
        rt.update(|s, _| {
            s.turns[0].phase = "completed".into();
            s.turns[0].state = "completed".into();
            s.turns[0].answer = "实际回复里可以提到正在处理".into();
        });
        settle(&mut rt);
        assert!(rect(&rt, "reply-0").is_some() && rect(&rt, "media-note").is_some());
    }

    #[test]
    fn mixed_and_plain_drafts_keep_user_spaces_and_newlines() {
        let (mut s, _rx) = fixture();
        s.receive(update(Some("a"), true));
        let raw = "  缩进\n\n下一行  \n";
        s.draft = TextEdit::new(raw);
        assert_eq!(composer::payload(&s).unwrap().0, raw);
        composer::insert(&mut s, "  缩进".len(), "文档.pdf".into(), vec![1], false).unwrap();
        assert_eq!(composer::payload(&s).unwrap().0, raw);
        s.draft = TextEdit::new("  \n\t");
        assert!(!s.can_send());
        s.draft = TextEdit::new(&format!(" {}", "文".repeat(8000)));
        assert!(s.too_long() && !s.can_send());
    }

    #[test]
    fn mixed_history_keeps_draft_line_breaks_and_hides_legacy_asr() {
        use activity_tests::{press, rect, settle};
        for (width, scale) in [(740., 1.), (740., 1.5), (1140., 2.)] {
            let (mut s, _rx) = fixture();
            s.receive(update(Some("a"), true));
            s.turns[0] = serde_json::from_value(serde_json::json!({
                "id":"msg", "question":"旧转录", "answer":"", "state":"completed",
                "parts":[
                    {"kind":"text","text":"前🙂 "},
                    {"kind":"voice","id":"left","name":"voice.wav","millis":1001,
                     "transcript":"原始听写","corrected":"旧纠正稿"},
                    {"kind":"voice","id":"right","name":"voice.wav","millis":3601000},
                    {"kind":"text","text":" 后\n下一行"},
                    {"kind":"file","id":"pdf","name":"会议.pdf","size":2048},
                    {"kind":"text","text":"。"}
                ]
            }))
            .unwrap();
            let mut rt = rune::Runtime::new(s, view, (width, 660.), rune::Env::new(true, scale));
            settle(&mut rt);
            let elems = rt.elements();
            let sent = elems
                .iter()
                .find(|e| e.key.as_deref() == Some("sent-text-0"))
                .unwrap();
            assert_eq!(
                // Rune isolates each inline link for bidi layout.
                sent.text
                    .as_deref()
                    .unwrap()
                    .replace(['\u{2068}', '\u{2069}'], ""),
                "前🙂 语音 00:02语音 01:00:01 后\n下一行会议.pdf。"
            );
            assert!(elems.iter().all(|e| {
                !["旧转录", "原始听写", "旧纠正稿"].iter().any(|x| {
                    e.text.as_deref().unwrap_or("").contains(x)
                        || e.label.as_deref().unwrap_or("").contains(x)
                })
            }));
            let a = rect(&rt, "media-left").unwrap();
            let b = rect(&rt, "media-right").unwrap();
            let f = rect(&rt, "media-pdf").unwrap();
            assert!(
                a[0] + a[2] <= b[0] + 1. && (a[1] - b[1]).abs() < 1. && b[2] > a[2] && f[1] > b[1],
                "{a:?} {b:?} {f:?}"
            );
            // With no live media backend the normal click path reports its offline state.
            for key in ["media-left", "media-right", "media-pdf"] {
                rt.state.media.status.clear();
                press(&mut rt, key);
                assert_eq!(rt.state.media.status, "暂未连接到服务器。", "{key}");
            }
        }
    }

    #[test]
    fn mixed_history_matches_draft_wrap_and_chip_labels() {
        use crate::wire::Part;
        use activity_tests::{rect, settle};
        for (width, scale) in [(740., 1.), (740., 1.5), (1140., 2.)] {
            let (mut s, _rx) = fixture();
            s.receive(update(Some("a"), true));
            let prefix = "请先看🙂这份文件，换行和顺序要保留。\n";
            let suffix = " 接着核对另外几个文件和后面的语音。";
            s.draft = TextEdit::new(format!("{prefix}{suffix}"));
            let file = "2026年-项目组-第一个文件名称需要用省略号居中压缩-第九期.xlsx";
            composer::insert(&mut s, prefix.len(), file.into(), vec![0], false).unwrap();
            let mut wav = vec![0; 3244];
            wav[..44].copy_from_slice(&[
                82, 73, 70, 70, 164, 12, 0, 0, 87, 65, 86, 69, 102, 109, 116, 32, 16, 0, 0, 0, 1,
                0, 1, 0, 128, 62, 0, 0, 0, 125, 0, 0, 2, 0, 16, 0, 100, 97, 116, 97, 128, 12, 0, 0,
            ]);
            let end = s.draft.text.len();
            composer::insert(&mut s, end, "voice.wav".into(), wav, true).unwrap();
            s.turns[0].parts = vec![
                Part {
                    kind: "text".into(),
                    text: prefix.into(),
                    ..Default::default()
                },
                Part {
                    kind: "file".into(),
                    id: "sheet".into(),
                    name: file.into(),
                    ..Default::default()
                },
                Part {
                    kind: "text".into(),
                    text: suffix.into(),
                    ..Default::default()
                },
                Part {
                    kind: "voice".into(),
                    id: "voice".into(),
                    millis: 100,
                    ..Default::default()
                },
            ];
            let mut rt = rune::Runtime::new(s, view, (width, 740.), rune::Env::new(true, scale));
            settle(&mut rt);
            let elems = rt.elements();
            let sent = elems
                .iter()
                .find(|e| e.key.as_deref() == Some("sent-text-0"))
                .unwrap();
            assert_eq!(
                // Rune isolates each inline link for bidi layout.
                sent.text
                    .as_deref()
                    .unwrap()
                    .replace(['\u{2068}', '\u{2069}'], ""),
                rt.state.draft.text.as_str()
            );
            let draft = rect(&rt, "draft-a").unwrap();
            assert!(
                (sent.rect[3] - draft[3]).abs() <= 1.,
                "{width} {scale} sent {:?} vs {draft:?}",
                sent.rect
            );
            for key in ["media-sheet", "media-voice"] {
                let [x, _, w, _] = rect(&rt, key).unwrap();
                assert!(
                    x >= sent.rect[0] - 1. && x + w <= sent.rect[0] + sent.rect[2] + 1.,
                    "{key} {x} {w} {:?}",
                    sent.rect
                );
            }
        }
    }

    #[test]
    fn mixed_bubble_with_playback_and_retry_lays_out_in_small_window() {
        use crate::wire::Part;
        let (mut s, _) = fixture();
        s.receive(update(Some("a"), true));
        s.turns[0].parts = vec![
            Part {
                kind: "text".into(),
                text: "请看".into(),
                ..Default::default()
            },
            Part {
                kind: "file".into(),
                name: "文档.pdf".into(),
                id: "file".into(),
                ..Default::default()
            },
            Part {
                kind: "voice".into(),
                name: "voice.wav".into(),
                millis: 1300,
                id: "voice".into(),
                ..Default::default()
            },
        ];
        s.turns[0].phase = "retry".into();
        let mut rt = rune::Runtime::new(s, view, (740., 535.), rune::Env::new(true, 1.5));
        rt.frame(0.);
        for key in ["media-file", "media-voice", "speech-retry"] {
            let b = rt
                .elements()
                .iter()
                .find(|e| e.key.as_deref() == Some(key))
                .unwrap()
                .rect;
            assert!(
                b[2] > 15. && b[3] > 10. && b[0] + b[2] <= 741.,
                "{key} {b:?}"
            );
        }
    }

    #[test]
    fn recording_meter_stays_between_timer_and_controls_and_leaves_with_take() {
        use activity_tests::{press, rect, settle};
        use rune::{Env, Runtime};
        for scale in [1., 1.5, 2.] {
            let (mut state, rx) = fixture();
            state.receive(update(Some("b"), true));
            state.draft = TextEdit::new("原草稿");
            let mut mic = composer::simulate(&mut state);
            let mut rt = Runtime::new(state, view, (740., 535.), Env::new(true, scale));
            settle(&mut rt);
            assert!(rect(&rt, "voice-meter").is_none());
            for amplitude in [0, 120, -1000, 8192, i16::MIN] {
                mic.feed(amplitude);
                rt.update(|s, tx| {
                    composer::poll(s, tx);
                });
                settle(&mut rt);
                let [x, y, w, h] = rect(&rt, "voice-meter").unwrap();
                let [left, _, width, _] = rect(&rt, "voice-status").unwrap();
                let [right, top, _, height] = rect(&rt, "discard-voice").unwrap();
                assert!(x >= left + width && w >= 100. && x + w <= right);
                assert!((y - top).abs() < 1. && h <= height + 1.);
                assert!(rect(&rt, "send-disabled").is_some());
            }
            press(&mut rt, "pause-voice");
            mic.acknowledge();
            rt.update(|s, tx| {
                composer::poll(s, tx);
            });
            settle(&mut rt);
            assert!(rect(&rt, "voice-meter").is_none());
            assert!(rect(&rt, "resume-voice").is_some());
            assert!(rect(&rt, "send-disabled").is_some());
            press(&mut rt, "discard-voice");
            assert!(matches!(
                mic.commands.try_recv(),
                Err(std::sync::mpsc::TryRecvError::Disconnected)
            ));
            assert!(rect(&rt, "voice-meter").is_none());
            assert_eq!(rt.state.draft.text, "原草稿");
            let mut mic = composer::simulate(&mut rt.state);
            for _ in 0..4 {
                mic.feed(2800);
            }
            rt.update(|s, tx| {
                composer::poll(s, tx);
            });
            settle(&mut rt);
            for _ in 0..2 {
                let [x, _, w, _] = rect(&rt, "pause-voice").unwrap();
                let [left, _, lw, _] = rect(&rt, "discard-voice").unwrap();
                let [right, _, _, _] = rect(&rt, "finish-voice").unwrap();
                assert!(left + lw <= x && x + w <= right);
                press(&mut rt, "pause-voice");
                mic.acknowledge();
                mic.feed(-32000);
                rt.update(|s, tx| {
                    composer::poll(s, tx);
                });
                settle(&mut rt);
                assert!(rect(&rt, "voice-meter").is_none());
                press(&mut rt, "resume-voice");
                mic.acknowledge();
                mic.feed(900);
                rt.update(|s, tx| {
                    composer::poll(s, tx);
                });
                settle(&mut rt);
                assert!(rect(&rt, "voice-meter").is_some());
            }
            press(&mut rt, "pause-voice");
            mic.acknowledge();
            rt.update(|s, tx| {
                composer::poll(s, tx);
            });
            settle(&mut rt);
            press(&mut rt, "finish-voice");
            assert_eq!(mic.commands.try_recv().unwrap(), recording::Input::Finish);
            assert!(rect(&rt, "voice-meter").is_none());
            mic.complete();
            rt.update(|s, tx| {
                composer::poll(s, tx);
            });
            settle(&mut rt);
            assert_eq!(rt.state.draft.pills().count(), 1);
            let (text, parts) = composer::payload(&rt.state).unwrap();
            assert_eq!(text, "原草稿");
            let audio = parts
                .iter()
                .find_map(|part| match part {
                    crate::wire::Outgoing::Voice { data, .. } => Some(&data.0),
                    _ => None,
                })
                .unwrap();
            assert_eq!(recording::duration(audio), Some(240));
            assert!(rect(&rt, "voice").is_some());
            assert!(rx.try_recv().is_err());
        }
    }

    #[test]
    fn picker_dismissal_keeps_draft_and_composer_controls() {
        use rune::{Env, Key, KeyEvent, Runtime};
        let (mut state, rx) = fixture();
        state.receive(update(Some("b"), true));
        let draft = "草稿\n".repeat(12);
        state.draft = TextEdit::new(&draft);
        let mut rt = Runtime::new(state, view, (740., 535.), Env::new(true, 1.5));
        rt.frame(0.);
        let bounds = |rt: &Runtime<Desktop>, key: &str| {
            rt.elements()
                .iter()
                .find(|e| e.key.as_deref() == Some(key))
                .unwrap_or_else(|| panic!("missing {key}"))
                .rect
        };
        let settle = |rt: &mut Runtime<Desktop>| {
            for _ in 0..90 {
                rt.frame(1. / 60.);
                if !rt.animating() {
                    break;
                }
            }
        };
        let press = |rt: &mut Runtime<Desktop>, key: &str| {
            let [x, y, w, h] = bounds(rt, key);
            let (x, y) = (x + w / 2., y + h / 2.);
            rt.pointer_move(x, y);
            rt.pointer_down(x, y);
            rt.pointer_up(x, y);
            settle(rt);
        };
        let editor = bounds(&rt, "editor");
        let history = bounds(&rt, "turns-b");
        let field = bounds(&rt, "draft-b");
        for key in ["attach", "voice"] {
            assert!(bounds(&rt, key)[2] > 0.);
            assert!(rt.state.editor.is_none());
            assert!(rx.try_recv().is_err());
        }
        for escape in [false, true] {
            press(&mut rt, "session-options");
            assert!(rt.state.editor.is_some());
            let [x, y, w, h] = bounds(&rt, "execution-settings");
            assert!(
                y >= history[1]
                    && y + h <= editor[1]
                    && x >= editor[0]
                    && x + w <= editor[0] + editor[2] + 1.,
                "panel {x} {y} {w} {h} history {history:?} editor {editor:?}"
            );
            assert_eq!(history, bounds(&rt, "turns-b"));
            assert_eq!(field, bounds(&rt, "draft-b"));
            press(&mut rt, "fast");
            if escape {
                rt.key(KeyEvent {
                    key: Key::Escape,
                    mods: Default::default(),
                });
                settle(&mut rt);
            } else {
                press(&mut rt, "send-disabled");
            }
            assert!(rt.state.editor.is_none());
            assert!(!rt.state.profile.as_ref().unwrap().current.fast);
            assert_eq!(rt.state.draft.text, draft);
            assert!(rx.try_recv().is_err());
        }
        press(&mut rt, "send");
        assert!(matches!(rx.try_recv(),Ok(Action::Send(id,msg)) if id=="b" && msg.text==draft));
    }

    #[test]
    fn caption_toggle_reclaims_width_without_changing_session_or_drafts() {
        use rune::{Env, Runtime};
        for (width, height, settings) in [(940., 680., false), (740., 535., true)] {
            let (mut state, rx) = fixture();
            state.receive(update(Some("b"), true));
            state.settings = settings;
            state.draft = TextEdit::new("未发送的草稿");
            let mut rt = Runtime::new(state, view, (width, height), Env::new(true, 1.));
            rt.frame(0.);
            for collapsed in [false, true, false] {
                let elements = rt.elements();
                let find = |key: &str| elements.iter().find(|e| e.key.as_deref() == Some(key));
                let toggle = find("toggle-sidebar").unwrap();
                let [x, y, w, h] = toggle.rect;
                assert_eq!(x + w / 2., CHAT_CAPTION_INSET + CONTROL_SMALL / 2.);
                assert_eq!(y + h / 2., TITLEBAR_HEIGHT / 2.);
                if !collapsed {
                    let [left, _, w_mark, _] = find("brand-mark").unwrap().rect;
                    assert_eq!(x + w / 2., left + w_mark / 2.);
                }
                assert_eq!(find("sidebar").is_none(), collapsed);
                assert_eq!(find("settings-scroll").is_some(), settings);
                assert_eq!(find("draft-b").is_some(), !settings);
                assert!(find("session-name").is_none());
                let left = if collapsed { 0. } else { SIDEBAR_WIDTH };
                let panel = find("main-panel").unwrap().rect;
                assert_eq!((panel[0], panel[2]), (left, width - left));
                assert_eq!(rt.state.selected, "b");
                assert_eq!(rt.state.binding.as_deref(), Some("binding/b"));
                assert_eq!(rt.state.draft.text, "未发送的草稿");
                assert_eq!(rt.state.turns[0].answer, "回答 b");
                assert!(rx.try_recv().is_err());
                rt.pointer_move(x + w / 2., y + h / 2.);
                rt.pointer_down(x + w / 2., y + h / 2.);
                rt.pointer_up(x + w / 2., y + h / 2.);
                // Rune keeps outgoing nodes in the tree during its exit transition.
                for _ in 0..120 {
                    rt.frame(1. / 60.);
                    if !rt.animating() {
                        break;
                    }
                }
                assert_eq!(rt.take_titlebar_action(), None);
                assert_eq!(rt.state.sidebar_collapsed, !collapsed);
            }
            rt.pointer_move(width / 2., TITLEBAR_HEIGHT / 2.);
            rt.pointer_down(width / 2., TITLEBAR_HEIGHT / 2.);
            assert_eq!(rt.take_titlebar_action(), Some(rune::TitlebarAction::Drag));
        }
    }

    #[test]
    fn same_name_sessions_keep_drafts_and_late_refresh_cannot_unlock_or_redirect_send() {
        let (mut s, rx) = fixture();
        s.draft = TextEdit::new("本机草稿");
        assert!(!s.can_send());
        s.receive(update(Some("a"), false));
        assert!(s.can_send());
        s.open("b");
        assert!(matches!(rx.try_recv(),Ok(Action::Open(id)) if id=="b"));
        assert!(s.turns.is_empty() && s.draft.text.is_empty());
        s.draft = TextEdit::new("远端草稿");
        s.receive(update(Some("a"), false));
        assert_eq!(s.heading, "远端B · 开发");
        assert!(!s.can_send());
        assert!(s.turns.is_empty());
        s.receive(update(Some("b"), true));
        assert_eq!(s.turns[0].answer, "回答 b");
        assert_eq!(s.cfg.name, "本机A");
        assert_eq!(s.state, State::Busy);
        s.send();
        assert!(
            matches!(rx.try_recv(),Ok(Action::Send(id,msg)) if id=="b" && msg.binding=="binding/b" && msg.text=="远端草稿")
        );
        s.receive(Event::SyncError("超时".into(), true));
        assert!(!s.can_send());
        s.open("a");
        s.receive(update(Some("a"), true));
        assert_eq!(s.draft.text, "本机草稿");
        assert_eq!(s.turns[0].answer, "回答 a");
        s.open("b");
        s.receive(update(Some("b"), true));
        assert_eq!(s.draft.text, "远端草稿");
        s.pending = true;
        assert!(!s.can_send());
    }

    #[test]
    fn disconnect_retains_target_and_reconnect_requires_explicit_send_with_fresh_binding() {
        let (mut s, rx) = fixture();
        s.receive(update(Some("b"), true));
        s.draft = TextEdit::new("保留我");
        s.receive(update(None, false));
        s.send();
        assert!(rx.try_recv().is_err());
        assert_eq!(s.selected, "b");
        assert_eq!(s.turns[0].question, "b");
        let mut event = update(Some("b"), false);
        if let Event::Chat(page, _, _) = &mut event {
            page.groups[1].agent = "B2".into();
            page.groups[1].ready = false;
            page.view.as_mut().unwrap().binding = "new/b".into();
        }
        s.receive(event);
        assert_eq!(s.heading, "B2 · 开发");
        assert_eq!(s.draft.text, "保留我");
        assert!(!s.can_send());
        s.groups[1].ready = true;
        assert!(rx.try_recv().is_err());
        s.send();
        let Action::Send(id, msg) = rx.try_recv().unwrap() else {
            panic!()
        };
        assert_eq!(id, "b");
        assert_eq!(msg.binding, "new/b");
        s.draft = TextEdit::new("下一条草稿");
        let mut ack = update(Some("b"), true);
        if let Event::Chat(_, sent, _) = &mut ack {
            *sent = Some(msg)
        }
        s.receive(ack);
        assert_eq!(s.draft.text, "下一条草稿");
    }

    #[test]
    fn agents_with_equal_names_keep_distinct_targets_after_sort_and_disconnect() {
        let (mut s, _rx) = fixture();
        s.receive(update(Some("b"), true));
        s.groups[1].sessions[0].main = false;
        let mut other = s.groups[1].clone();
        for g in &mut s.groups {
            g.agent = "办公室".into();
        }
        other.agent = "办公室".into();
        s.groups[1].sessions.push(Session {
            key: None,
            icon: "chat".into(),
            appearance_version: Some(0),
            archive_binding: String::new(),
            pin_binding: String::new(),
            pin_order: 0,
            archived_at: None,
            paused: false,
            busy: false,
            waiting: 0,
            id: "0000-b114a".into(),
            name: "会话 01".into(),
            main: true,
            pending: false,
        });
        other.sessions[0].id = "c".into();
        other.sessions.push(Session {
            key: None,
            icon: "chat".into(),
            appearance_version: Some(0),
            archive_binding: String::new(),
            pin_binding: String::new(),
            pin_order: 0,
            archived_at: None,
            paused: false,
            busy: false,
            waiting: 0,
            id: "0000-c114a".into(),
            name: "会话 01".into(),
            main: true,
            pending: false,
        });
        s.groups.push(other);
        s.select("a");
        assert_eq!(s.heading, "办公室 · 本机 · 开发");
        s.select("b");
        assert_eq!(s.heading, "办公室 · b114a · 开发");
        s.groups.reverse();
        s.select("c");
        assert_eq!(s.heading, "办公室 · c114a · 开发");
        s.receive(update(None, false));
        assert_eq!(s.heading, "办公室 · c114a · 开发");
        assert!(!s.can_send());
    }

    #[test]
    fn message_length_guard_counts_text_not_utf8_bytes() {
        let (mut s, rx) = fixture();
        s.receive(update(Some("a"), true));
        s.draft = TextEdit::new(&"文".repeat(8001));
        s.send();
        assert!(rx.try_recv().is_err());
        assert!(s.too_long() && !s.can_send());
        s.draft = TextEdit::new(&"文".repeat(8000));
        assert!(!s.too_long() && s.can_send());
    }

    mod archive_tests {
        use super::*;
        include!("desktop/archive_tests.rs");
    }
    mod folder_tests {
        use super::*;
        include!("desktop/folder_tests.rs");
    }
    mod project_tests {
        use super::*;
        include!("desktop/project_tests.rs");
    }
    mod create_tests {
        use super::*;
        include!("desktop/session_create_tests.rs");
    }
    mod appearance_tests {
        use super::*;
        include!("desktop/session_editor_tests.rs");
    }
    mod activity_tests {
        use super::*;
        include!("desktop/activity_tests.rs");
    }
    mod cancel_tests {
        use super::*;
        include!("desktop/cancel_tests.rs");
    }
    mod host_tests {
        use super::*;
        include!("desktop/host_tests.rs");
    }
    mod draft_tests {
        use super::*;
        include!("desktop/draft_tests.rs");
    }
    mod transcript_tests {
        use super::*;
        include!("desktop/transcript_tests.rs");
    }
    mod sidebar_size_tests {
        use super::*;
        include!("desktop/sidebar_size_tests.rs");
    }
    pub(super) mod caption_tests {
        use super::*;
        include!("desktop/caption_tests.rs");
    }
    #[test]
    fn session_controls_pause_resume_and_queue_without_losing_draft() {
        use caption_tests::{press, settle};
        use rune::{Env, Runtime};
        let (mut s, rx) = fixture();
        let snapshot = |paused: bool| {
            let mut event = update(Some("b"), true);
            if let Event::Chat(page, _, _) = &mut event {
                let v = page.view.as_mut().unwrap();
                v.pending = true;
                v.can_start_context = false;
                v.control=Some(serde_json::from_value(serde_json::json!({
                    "version":if paused {"v2"} else {"v1"}, "paused":paused,"busy":true,"online":true,"supported":true,
                    "currentCall":{"id":"A","summary":"核对记录","state":if paused {"suspended"} else {"running"},"source":"网页对话","async":false,"selector":"replyTo:","at":100},
                    "waitingCalls":[{"id":"B","summary":"汇总","state":"queued","source":"桌面对话","async":false,"selector":"replyTo:","at":101}]
                })).unwrap());
            }
            event
        };
        s.receive(snapshot(false));
        s.draft = TextEdit::new("下一条");
        let mut rt = Runtime::new(s, view, (770., 595.), Env::new(true, 1.));
        settle(&mut rt);
        // Both remote and local sessions default to the projected activity.
        press(&mut rt, "transcript-grip");
        assert!(rt.state.transcript.open && rt.state.can_send());
        assert!(activity_tests::rect(&rt, "tab-queue").is_some());
        assert!(activity_tests::rect(&rt, "tab-activity").is_some());
        assert!(activity_tests::rect(&rt, "tab-journal").is_some());
        press(&mut rt, "tab-queue");
        for id in ["call-A", "call-B"] {
            assert!(rt.elements().iter().any(|e| e.key.as_deref() == Some(id)));
        }
        press(&mut rt, "session-toggle");
        assert!(
            matches!(rx.try_recv(),Ok(Action::Pause{id,version,pause:true,..}) if id=="b"&&version=="v1")
        );
        rt.state.receive(snapshot(true));
        let mut rt = Runtime::new(rt.state, view, (770., 595.), Env::new(true, 1.));
        settle(&mut rt);
        assert!(rt.state.can_send() && !context_ui::available(&rt.state));
        press(&mut rt, "session-toggle");
        assert!(
            matches!(rx.try_recv(),Ok(Action::Pause{id,version,pause:false,..}) if id=="b"&&version=="v2")
        );
        rt.state.receive(snapshot(true));
        rt.state.send();
        assert!(matches!(rx.try_recv(),Ok(Action::Send(id,msg)) if id=="b"&&msg.text=="下一条"));
    }
    mod context_tests {
        use super::*;
        include!("desktop/context_tests.rs");
    }
    mod local_tests {
        include!("desktop/local_tests.rs");
    }

    #[cfg(feature = "ui-preview")]
    include!("../../../../design/native/preview.rs");
}
