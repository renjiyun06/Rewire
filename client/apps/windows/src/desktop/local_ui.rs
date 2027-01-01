//! Only the final Save writes local settings. A navigation request is resumed
//! after the worker reports success, never on validation or I/O failure.
use super::*;

#[derive(Debug, PartialEq)]
pub(super) enum Destination {
    Chat,
    Direct(String),
    StartDirect,
    Host(String),
    File(projects::Branch),
    Session(String),
    Overview(String, Option<String>),
    New(CreateTarget),
    Tray,
    Logout,
    Exit,
}

impl Desktop {
    pub(super) fn in_chat(&self) -> bool {
        !self.settings
            && self.host.is_none()
            && self.projects.file.is_none()
            && self.direct.current().is_none()
    }
    pub(super) fn enter_settings(&mut self) {
        if !self.ctl.authorized() {
            return;
        }
        self.menu = None;
        self.archive.menu = None;
        self.usage_open = false;
        if self.settings || self.working {
            return;
        }
        host_ui::leave(self);
        self.projects.close_file();
        self.direct.leave();
        self.editor = None;
        self.name = TextEdit::new(&self.cfg.name);
        self.guide.leave();
        self.mcp.reset(&self.cfg);
        self.show_transcript(false);
        self.media.suspend();
        self.settings = true;
        activity_ui::subscribe(self);
        self.appearance = None;
        self.error.clear();
    }
    pub(super) fn dirty(&self) -> bool {
        self.settings
            && (self.name.text != self.cfg.name
                || self.guide.staged.is_some()
                || self.mcp.dirty(&self.cfg))
    }
    pub(super) fn navigate(&mut self, dest: Destination, tx: &mut Tx) {
        self.menu = None;
        if self.settings && self.working {
            return;
        }
        if self.dirty() {
            self.departure = Some(dest);
            return;
        }
        self.depart(dest, tx);
    }
    fn depart(&mut self, dest: Destination, tx: &mut Tx) {
        let was_settings = self.settings;
        if was_settings {
            self.settings = false;
            self.name = TextEdit::new(&self.cfg.name);
            self.guide.leave();
            self.mcp.reset(&self.cfg);
            self.error.clear();
        }
        if !matches!(
            dest,
            Destination::StartDirect
                | Destination::Direct(_)
                | Destination::Tray
                | Destination::Exit
        ) {
            self.direct.leave();
        }
        if !matches!(dest, Destination::Host(_) | Destination::StartDirect) {
            host_ui::leave(self);
        }
        self.projects.close_file();
        match dest {
            Destination::Direct(id) => direct::open(self, tx, id),
            Destination::StartDirect => direct::start(self, tx),
            Destination::Host(id) => host_ui::open(self, &id),
            Destination::File(file) => projects::open_file(self, tx, file),
            Destination::Chat => {}
            Destination::Overview(id, target) => {
                // This shortcut must not change the original tree's scroll or folds.
                if !self.working
                    && locate(&self.groups, &id).is_some_and(|(_, row)| row.archived_at.is_none())
                {
                    self.archive.showing = false;
                    self.open(&id);
                    self.overview.jump = target;
                    overview::reveal(self, tx);
                }
            }
            Destination::Session(id) => {
                let jump = self.selected != id;
                self.open(&id);
                if jump && self.selected == id && !self.archived() {
                    self.overview.jump = self.overview.first_unread(&id);
                }
                if let Some((group, _)) = locate(&self.groups, &id)
                    && !self.archive.showing
                {
                    self.folders
                        .expand_section(&format!("host:{}", agent_id(group)));
                }
                if self.selected == id
                    && !self.archive.showing
                    && let Some(tree) =
                        locate(&self.groups, &id).and_then(|(g, _)| g.outline.as_ref())
                {
                    self.folders.reveal(tree, &id);
                    tx.scroll_into_view(format!("item-{id}"));
                }
                if self.media.inserting() {
                    tx.request_poll();
                }
            }
            Destination::New(target) => session_editor::new_session(self, tx, target),
            Destination::Logout => {
                login::logout(self);
                return;
            }
            Destination::Tray => tx.close_window(),
            Destination::Exit => self.close(),
        }
        activity_ui::subscribe(self);
    }
    pub(super) fn close_request(&mut self) -> rune::CloseResponse {
        if !self.ctl.authorized() {
            return rune::CloseResponse::Close;
        }
        self.menu = None;
        self.archive.menu = None;
        if self.settings && self.working {
            return rune::CloseResponse::Defer;
        }
        if self.dirty() {
            if self.departure.is_none() {
                self.departure = Some(Destination::Tray)
            }
            return rune::CloseResponse::Defer;
        }
        rune::CloseResponse::Close
    }
    fn save(&mut self) {
        if self.working || !self.dirty() {
            return;
        }
        if !self.mcp.stage(true) {
            self.departure = None;
            return;
        }
        let mut cfg = self.cfg.clone();
        cfg.mcp = self.mcp.draft.clone();
        cfg.name = self.name.text.trim().to_owned();
        self.guide.cancel_review();
        self.guide.notice = None;
        if let Err(e) = cfg.validate() {
            self.departure = None;
            self.guide.notice = Some((e.to_string(), true));
            return;
        }
        self.working = true;
        self.ctl
            .request(Action::Save(cfg, self.guide.staged.clone()));
    }
    pub(super) fn saved(&mut self, cfg: Config, error: Option<String>) {
        let reconnect = cfg.name != self.cfg.name || cfg.mcp != self.cfg.mcp;
        self.cfg = cfg;
        self.working = false;
        if let Some(err) = error {
            self.departure = None;
            self.guide.notice = Some((err, true));
            return;
        }
        self.name = TextEdit::new(&self.cfg.name);
        self.guide.staged = None;
        self.guide.notice = Some((
            (if reconnect {
                "已保存，当前任务结束后重新连接。"
            } else {
                "已保存"
            })
            .into(),
            false,
        ));
    }
    pub(super) fn finish_departure(&mut self, tx: &mut Tx) {
        if let Some(dest) = self.departure.take() {
            self.depart(dest, tx)
        }
    }
}

pub(super) fn escape_to_chat(root: El) -> El {
    root.key_layer(|s: &mut Desktop, ev: &rune::KeyEvent, tx: &mut Tx| {
        if ev.key != rune::Key::Escape || ev.mods != Default::default() {
            return false;
        }
        s.navigate(Destination::Chat, tx);
        true
    })
}

fn action(s: &Desktop, key: &'static str, title: &'static str) -> El {
    if !s.working && s.dirty() {
        return button(key, title, true, |s, _| s.save());
    }
    row()
        .role("button")
        .key(key)
        .aria_disabled(true)
        .label(title)
        .center()
        .h(CONTROL_NORMAL)
        .px(SPACE_MD)
        .radius(RADIUS_ROW)
        .fill(c(COLOR_HOVER))
        .child(label(
            if s.working { "保存中…" } else { title },
            TYPE_UI,
            WEIGHT_CONTROL,
            QUIET,
        ))
}

pub(super) fn prompt(s: &Desktop) -> El {
    let mut buttons = row().w_full().items_center().gap(SPACE_SM);
    if !s.working {
        buttons = buttons
            .child(button("stay", "继续编辑", false, |s, _| {
                s.departure = None
            }))
            .child(space())
            .child(button("discard", "不保存", false, |s, tx| {
                s.finish_departure(tx)
            }));
    } else {
        buttons = buttons.child(space())
    }
    let note = if s.guide.staged.is_some() {
        "离开前保存本机设置和选定的 AGENTS.md 改动？"
    } else if s.mcp.dirty(&s.cfg) {
        "离开前保存本机设置中的修改？"
    } else {
        "离开前保存对代理名的修改？"
    };
    col()
        .key("leave-dialog")
        .role("alertdialog")
        .label("有未保存的更改")
        .pin(Some(0.), Some(0.), Some(0.), Some(0.))
        .center()
        .fill(Color::BLACK.alpha(0.13))
        .modal(false, |s: &mut Desktop| {
            if !s.working {
                s.departure = None
            }
        })
        .child(
            col()
                .w(344.)
                .padding(SPACE_LG)
                .gap(SPACE_MD)
                .fill(c(WHITE))
                .radius(RADIUS_SOFT)
                .shadow(4., 24., Color::BLACK.alpha(0.14))
                .child(label("有未保存的更改", TYPE_TITLE, WEIGHT_TITLE, INK))
                .child(label(note, TYPE_UI, WEIGHT_UI, SUB).wrap().w_full())
                .child(buttons.child(action(s, "save-leave", "保存并离开"))),
        )
}

pub(super) fn settings(s: &Desktop) -> El {
    if let Some(editor) = mcp_ui::editor(s) {
        return editor;
    }
    if let Some(review) = guide_ui::review(s) {
        return review;
    }
    let field = if s.working {
        label(&s.name.text, TYPE_BODY, WEIGHT_BODY, SUB).max_lines(1)
    } else {
        text_input(&s.name, font(TYPE_BODY, WEIGHT_BODY))
            .selection_color(c(COLOR_SELECTION))
            .caret_color(c(INK))
            .key("agent-name")
            .label("代理名")
            .color(c(INK))
            .single_line()
            .w_full()
            .placeholder("输入代理名", c(QUIET))
            .on_edit(|s: &mut Desktop| {
                s.guide.notice = None;
                &mut s.name
            })
    };
    let identity = row()
        .w_full()
        .items_center()
        .gap(SPACE_LG)
        .child(label("代理名", TYPE_BODY, WEIGHT_GROUP, INK))
        .child(space())
        .child(
            row()
                .h(CONTROL_NORMAL)
                .w(236.)
                .items_center()
                .px(SPACE_MD)
                .radius(RADIUS_FIELD)
                .border(CONTROL_STROKE, c(COLOR_OUTLINE))
                .help("修改名称后，代理会在当前任务结束后重新连接")
                .child(field),
        );
    let mut form = col()
        .key("options")
        .w_full()
        .px(CHAT_GUTTER)
        .py(SPACE_MD)
        .gap(SPACE_LG)
        .child(identity)
        .child(line())
        .child(guide_ui::section(s))
        .child(line())
        .child(mcp_ui::section(s))
        .child(line())
        .child(
            row()
                .w_full()
                .items_center()
                .gap(SPACE_MD)
                .child(
                    col()
                        .grow(1.)
                        .min_w(0.)
                        .gap(SPACE_XS)
                        .child(label("后台运行", TYPE_BODY, WEIGHT_GROUP, INK))
                        .child(
                            label(
                                "关闭窗口会收回托盘，退出代理会中断任务。",
                                TYPE_UI,
                                WEIGHT_UI,
                                SUB,
                            )
                            .wrap()
                            .w_full(),
                        ),
                )
                .child(button("exit", "退出代理", false, |s, tx| {
                    s.navigate(Destination::Exit, tx)
                })),
        );
    if let Some((msg, true)) = &s.guide.notice {
        form = form.child(label(msg, TYPE_UI, WEIGHT_UI, DANGER).wrap().w_full())
    }
    let mut footer = row()
        .w_full()
        .gap(SPACE_SM)
        .items_center()
        .child(label(
            format!("Rewire v{VERSION}"),
            TYPE_NOTE,
            WEIGHT_NOTE,
            QUIET,
        ))
        .child(space());
    if s.dirty() {
        footer = footer.child(label("未保存", TYPE_NOTE, WEIGHT_CONTROL, COLOR_ACTIVE));
    } else if let Some((msg, false)) = &s.guide.notice {
        footer = footer.child(
            label(msg, TYPE_NOTE, WEIGHT_NOTE, COLOR_ACTIVE)
                .min_w(0.)
                .max_lines(1)
                .shrink()
                .help_when_truncated(msg),
        );
    }
    footer = footer
        .child(button("back", "返回会话", false, |s, tx| {
            s.navigate(Destination::Chat, tx)
        }))
        .child(action(s, "save", "保存"));
    page(
        "local-settings",
        "settings-scroll",
        "settings-footer",
        form,
        footer,
    )
}

// Shared geometry keeps the header and actions in place when the content scrolls.
pub(super) fn page(
    name: &'static str,
    scroll: impl Into<String>,
    actions: &'static str,
    form: El,
    footer: El,
) -> El {
    col()
        .key(name)
        .w_full()
        .min_h(0.)
        .grow(1.)
        .items_center()
        .child(
            col()
                .w_full()
                .max_w(CHAT_COLUMN)
                .min_h(0.)
                .grow(1.)
                .child(
                    col()
                        .key(scroll.into())
                        .w_full()
                        .grow(1.)
                        .min_h(0.)
                        .scroll(ScrollSpec {
                            stick_bottom: false,
                        })
                        .child(form),
                )
                .child(
                    col()
                        .key(actions)
                        .w_full()
                        .px(CHAT_GUTTER)
                        .pb(SPACE_LG)
                        .gap(SPACE_MD)
                        .child(line())
                        .child(footer),
                ),
        )
}
