//! The directory filter never changes the selected conversation. An archived
//! conversation keeps its history and draft and can only be read or restored.
use super::*;
use crate::wire::{ArchiveRequest, PinRequest, Session};

#[derive(Clone, PartialEq, Eq)]
pub(super) struct RowMenu {
    pub id: String,
    pub archive: Option<ArchiveRequest>,
    pub pin: Option<PinRequest>,
    pub placement: Option<folders::Target>,
}

impl RowMenu {
    pub(super) fn for_session(group: &Group, row: &Session) -> Option<Self> {
        // A main session can be pinned but never archived. Older servers
        // may offer only archive actions, or no actions on a given row.
        let pin = group.outline.is_none().then(|| row.pin_request()).flatten();
        let archive = row.archive_request();
        let placement = group
            .outline
            .as_ref()
            .filter(|o| row.archived_at.is_none() && !o.folders.is_empty())
            .map(|_| folders::Target::new(group, &row.id));
        (pin.is_some() || archive.is_some() || placement.is_some()).then(|| Self {
            id: row.id.clone(),
            archive,
            pin,
            placement,
        })
    }
}

#[derive(Default)]
pub(super) struct Archive {
    pub showing: bool,
    pub read_only: bool,
    pub menu: Option<RowMenu>,
    pub pending_pin: Option<PinRequest>,
    pub issue: Option<String>,
    hovered: Option<String>,
    focused: Option<String>,
}

impl Desktop {
    pub(super) fn archived(&self) -> bool {
        self.archive.read_only
    }

    pub(super) fn show_archive(&mut self, showing: bool, tx: &mut Tx) {
        self.sidebar_collapsed = false;
        self.archive.menu = None;
        self.archive.issue = None;
        self.archive.showing = showing;
        self.folders.dismiss();
        tx.focus(
            if showing {
                "archive-back"
            } else {
                "archive-open"
            },
            false,
        );
    }

    pub(super) fn pin_session(&mut self, request: PinRequest) {
        self.archive.menu = None;
        if self.working {
            return;
        }
        if let Err(e) = request.check(&self.groups) {
            self.archive.issue = Some(e.to_string());
            return;
        }
        self.archive.issue = None;
        self.archive.pending_pin = Some(request.clone());
        self.working = true;
        self.ctl.request(Action::Pin(request));
    }

    // Keep the moved row visible in long lists. A passive refresh from another
    // client must never take over local scrolling.
    pub(super) fn receive_directory(&mut self, event: Event, tx: &mut Tx) {
        let explicit = matches!(event, Event::Chat(_, _, true));
        let reveal = explicit.then(|| self.archive.pending_pin.take()).flatten();
        let changed = matches!(&event, Event::Chat(page, _, true)
            if page.view.as_ref().is_some_and(|v| v.id != self.selected));
        let restoring = explicit && self.archived();
        self.receive(event);
        if explicit {
            folders::received(self, tx, changed || (restoring && !self.archived()));
        }
        if !self.working {
            self.archive.pending_pin = None;
            self.folders.pending = None;
        }
        if let Some(request) = reveal
            && !self.archive.showing
            && let Some((_, row)) = locate(&self.groups, &request.id)
            && row.archived_at.is_none()
            && (row.pin_order > 0) == request.pin
        {
            tx.scroll_into_view(format!("item-{}", row.id));
        }
    }

    pub(super) fn move_session(&mut self, request: ArchiveRequest) {
        self.archive.menu = None;
        if self.working {
            return;
        }
        if let Err(e) = request.check(&self.groups) {
            self.archive.issue = Some(e.to_string());
            return;
        }
        self.archive.issue = None;
        self.working = true;
        self.ctl.request(Action::Archive(request));
    }
}

pub(super) fn supported(s: &Desktop) -> bool {
    s.archive.showing
        || s.groups
            .iter()
            .any(|g| g.directory().any(|e| !e.archive_binding.is_empty()))
}

pub(super) fn count(s: &Desktop) -> usize {
    s.groups.iter().map(|g| g.archived_sessions.len()).sum()
}

pub(super) fn navigation(s: &Desktop, back: bool) -> El {
    let n = count(s);
    let mut item = row()
        .key(if back { "archive-back" } else { "archive-open" })
        .role("button")
        .label(if back {
            "返回会话列表".into()
        } else {
            format!("已归档，{n} 个会话")
        })
        .focusable(true)
        .cursor(rune::Cursor::Pointer)
        .h(CONTROL_NORMAL)
        .grow(1.)
        .min_w(0.)
        .items_center()
        .px(SPACE_SM)
        .gap(SPACE_SM)
        .radius(RADIUS_ROW)
        .hover(c(COLOR_HOVER))
        .child(icon(if back { &ARROW_LEFT } else { &ARCHIVE }, CONTROL_ICON).color(c(SUB)))
        .child(label(
            "已归档",
            TYPE_UI,
            WEIGHT_UI,
            if back { INK } else { SUB },
        ))
        .on_press(move |s: &mut Desktop, tx: &mut Tx| s.show_archive(!back, tx));
    if back {
        item = item.help("返回会话列表");
    }
    if n > 0 {
        item = item.child(
            label(n.to_string(), TYPE_NOTE, WEIGHT_NOTE, QUIET)
                .min_w(0.)
                .shrink()
                .max_lines(1)
                .help_when_truncated(n.to_string()),
        );
    }
    item
}

pub(super) fn footer(s: &Desktop) -> El {
    let mut foot = col().w_full().gap(SPACE_XS);
    if let Some(reason) = &s.archive.issue {
        foot = foot.child(
            row()
                .key("archive-issue")
                .w_full()
                .items_center()
                .pl(SPACE_SM)
                .child(
                    label(reason, TYPE_NOTE, WEIGHT_NOTE, DANGER)
                        .min_w(0.)
                        .grow(1.)
                        .wrap(),
                )
                .child(
                    row()
                        .size(CONTROL_SMALL, CONTROL_SMALL)
                        .center()
                        .role("button")
                        .key("archive-dismiss")
                        .label("关闭会话操作提示")
                        .focusable(true)
                        .radius(RADIUS_ROW)
                        .hover(c(COLOR_HOVER))
                        .child(icon(&CLOSE, CONTROL_ICON).color(c(SUB)))
                        .on_press(|s: &mut Desktop| s.archive.issue = None),
                ),
        );
    }
    if !matches!(s.state, State::Ready | State::Busy) {
        let (badge, color) = s.badge();
        let mut status = row()
            .key("local-status")
            .w_full()
            .items_center()
            .px(SPACE_SM)
            .gap(SPACE_XS)
            .h(CONTROL_SMALL);
        if matches!(s.state, State::Setup | State::Offline) {
            status = status.child(icon(&WARN, CONTROL_ICON).color(c(color)));
        }
        foot =
            foot.child(status.child(label(format!("本机{badge}"), TYPE_NOTE, WEIGHT_NOTE, color)));
    }
    let mut actions = row()
        .key("sidebar-footer")
        .w_full()
        .h(CONTROL_NORMAL)
        .gap(SPACE_XS);
    actions = actions.child(if !s.archive.showing && supported(s) {
        navigation(s, false)
    } else {
        space()
    });
    foot.child(
        actions.child(
            row()
                .key("settings")
                .role("button")
                .focusable(true)
                .cursor(rune::Cursor::Pointer)
                .label("本机设置")
                .help("本机设置")
                .size(CONTROL_NORMAL, CONTROL_NORMAL)
                .center()
                .radius(RADIUS_ROW)
                .hover(c(if s.settings { TINT } else { COLOR_HOVER }))
                .fill(c(if s.settings { TINT } else { SIDEBAR }))
                .child(icon(&SETTINGS, CONTROL_ICON).color(c(if s.settings { INK } else { SUB })))
                .on_press(Desktop::enter_settings),
        ),
    )
}

fn key(id: &str) -> String {
    format!("session-more-{id}")
}

fn track_row(current: &mut Option<String>, id: &str, inside: bool) {
    if inside {
        *current = Some(id.to_owned());
    } else if current.as_deref() == Some(id) {
        *current = None;
    }
}

pub(super) fn session_row(
    s: &Desktop,
    group: &Group,
    session: &Session,
    item: El,
    chosen: bool,
) -> El {
    let fill = c(if chosen { CHAT_NAV_FILL } else { SIDEBAR });
    let hover = c(if chosen { CHAT_NAV_FILL } else { COLOR_HOVER });
    let Some(request) = RowMenu::for_session(group, session) else {
        return item.w_full().pr(SPACE_MD).fill(fill).hover(hover);
    };
    let active = s.archive.menu.as_ref() == Some(&request);
    let id = session.id.as_str();
    let visible = active
        || s.archive.hovered.as_deref() == Some(id)
        || s.archive.focused.as_deref() == Some(id);
    let focus_id = id.to_owned();
    let focus = move |s: &mut Desktop, inside: bool, tx: &mut Tx| {
        track_row(
            &mut s.archive.focused,
            &focus_id,
            inside && tx.focus_visible(),
        );
    };
    let mut more = row()
        .key(key(&session.id))
        .role("button")
        .label(format!("{} · 更多操作", session.name))
        .help("更多操作")
        .has_popup(rune::HasPopup::Menu)
        .expanded(active)
        .cursor(rune::Cursor::Pointer)
        .focusable(true)
        .on_focus_change(focus.clone())
        .size(CONTROL_SMALL, CONTROL_SMALL)
        .center()
        .gap(3.)
        .radius(RADIUS_ROW)
        .hover(c(COLOR_HOVER))
        .on_press(move |s: &mut Desktop| {
            if !s.working {
                s.archive.menu = Some(request.clone());
            }
        });
    // Keep the button in the tab order and at its normal hit position, but
    // take it out of the row layout while hidden so all statuses align.
    let item = if visible {
        for _ in 0..3 {
            more = more.child(el().size(3., 3.).radius(1.5).fill(c(SUB)));
        }
        item.grow(1.).pr(SPACE_XS)
    } else {
        more = more.pin(
            None,
            Some((CHAT_NAV_HEIGHT - CONTROL_SMALL) / 2.),
            Some(SPACE_XS),
            None,
        );
        item.grow(1.).pr(SPACE_MD - SPACE_XS)
    };
    let hover_id = id.to_owned();
    row()
        .key(format!("session-row-{id}"))
        .w_full()
        .hover_group()
        .on_hover_change(move |s: &mut Desktop, inside, _| {
            track_row(&mut s.archive.hovered, &hover_id, inside);
        })
        .child(
            row()
                .w_full()
                .items_center()
                .radius(RADIUS_ROW)
                .pr(SPACE_XS)
                .fill(fill)
                .group_fill(hover)
                .child(item.on_focus_change(focus))
                .child(more),
        )
}

pub(super) fn menu(s: &Desktop, menu: &RowMenu) -> El {
    let anchor = key(&menu.id);
    let mut popover = col()
        .key("archive-menu")
        .role("menu")
        .label("会话操作")
        .modal(true, |s: &mut Desktop| s.archive.menu = None)
        .focus_return(anchor.clone())
        .anchored_fit(anchor, rune::Side::Bottom, rune::Align::End, SPACE_XS)
        .anchored_margin(SPACE_SM)
        .w(MENU_PANEL)
        .border(CONTROL_STROKE, c(LINE))
        .radius(RADIUS_FIELD)
        .fill(c(WHITE))
        .shadow(4., 16., Color::BLACK.alpha(0.12))
        .padding(SPACE_XS)
        .focus_group();
    if let Some(target) = &menu.placement {
        popover = popover.child(folders::move_command(s, target));
    }
    if let Some(pin) = menu.pin.clone() {
        popover = popover.child(caption::command(
            "pin-action",
            session_editor::pin_icon(),
            if pin.pin {
                "置顶会话"
            } else {
                "取消置顶"
            },
            !s.working && pin.check(&s.groups).is_ok(),
            move |s, _| s.pin_session(pin.clone()),
        ));
    }
    let Some(request) = &menu.archive else {
        return popover;
    };
    let error = request.check(&s.groups).err();
    let enabled = error.is_none() && !s.working;
    let request = request.clone();
    let (title, glyph) = if request.archive {
        ("归档会话", &ARCHIVE)
    } else {
        ("移回列表", &RESET)
    };
    popover = popover.child(caption::command(
        "archive-action",
        glyph,
        title,
        enabled,
        move |s, _| s.move_session(request.clone()),
    ));
    if let Some(error) = error {
        popover = popover.child(
            label(error.to_string(), TYPE_NOTE, WEIGHT_NOTE, SUB)
                .w_full()
                .px(SPACE_SM)
                .py(SPACE_XS)
                .wrap(),
        );
    }
    popover
}

pub(super) fn read_only(s: &Desktop) -> El {
    let mut bar = row()
        .key("archived-history")
        .w_full()
        .items_center()
        .gap(SPACE_SM)
        .pt(SPACE_SM)
        .child(icon(&ARCHIVE, CONTROL_ICON).color(c(SUB)))
        .child(
            label(
                if !s.draft.text.is_empty() || s.media.inserting() {
                    "已归档 · 草稿已保留，移回列表后可继续编辑"
                } else {
                    "已归档 · 移回列表后可继续对话"
                },
                TYPE_UI,
                WEIGHT_UI,
                SUB,
            )
            .min_w(0.)
            .grow(1.)
            .wrap(),
        );
    if let Some(request) = locate(&s.groups, &s.selected).and_then(|(_, t)| t.archive_request()) {
        bar = bar.child(
            button("archive-restore", "移回列表", false, move |s, _| {
                if s.selected == request.id {
                    s.move_session(request.clone());
                }
            })
            .disabled(s.working),
        );
    }
    let mut panel = col().w_full().gap(SPACE_XS).child(line()).child(bar);
    if let Some(issue) = s.archive.issue.as_ref().filter(|_| s.sidebar_collapsed) {
        panel = panel.child(label(issue, TYPE_NOTE, WEIGHT_NOTE, DANGER).w_full().wrap());
    } else if !s.error.is_empty() {
        panel = panel.child(
            label(&s.error, TYPE_NOTE, WEIGHT_NOTE, DANGER)
                .w_full()
                .wrap(),
        );
    } else if !s.media.status.is_empty() {
        panel = panel.child(
            label(&s.media.status, TYPE_NOTE, WEIGHT_NOTE, SUB)
                .w_full()
                .wrap(),
        );
    }
    panel
}
