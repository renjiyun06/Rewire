//! File changes are proposed, reviewed, and only written by the local settings worker.
use super::*;
use crate::guide::{self, Change, Source};

enum Screen {
    Read(String),
    Review(Change),
}

#[derive(Default)]
pub(super) struct Panel {
    screen: Option<Screen>,
    proposal: Option<Change>,
    pub(super) staged: Option<Change>,
    pub(super) notice: Option<(String, bool)>,
}

impl Panel {
    #[cfg(all(test, feature = "ui-preview"))]
    pub(super) fn preview_default_for_test(&mut self, workspace: &std::path::Path) {
        self.preview(Change::prepare(workspace, Source::Default).map(Screen::Review))
    }
    pub(super) fn receive(&mut self, change: Change) {
        self.proposal = Some(change)
    }
    fn return_proposal(&mut self, change: Change) {
        if matches!(change.source, Source::Chat(_)) && self.proposal.is_none() {
            self.proposal = Some(change);
        }
    }
    pub(super) fn cancel_review(&mut self) {
        if let Some(Screen::Review(change)) = self.screen.take() {
            self.return_proposal(change);
        }
    }
    fn undo(&mut self) {
        if let Some(change) = self.staged.take() {
            self.return_proposal(change)
        }
        self.notice = None;
    }
    pub(super) fn leave(&mut self) {
        self.cancel_review();
        self.undo();
    }
    fn preview(&mut self, result: Result<Screen>) {
        self.notice = None;
        match result {
            Ok(screen) => self.screen = Some(screen),
            Err(err) => self.notice = Some((err.to_string(), true)),
        }
    }
    fn stage(&mut self) {
        if let Some(Screen::Review(change)) = self.screen.take() {
            self.staged = Some(change);
            self.notice = None;
        }
    }
}

pub(super) fn section(s: &Desktop) -> El {
    let mut actions = row()
        .key("guide-row")
        .w_full()
        .items_center()
        .gap(SPACE_SM)
        .child(label("AGENTS.md", TYPE_BODY, WEIGHT_GROUP, INK))
        .child(space());
    if let Some(change) = &s.guide.staged {
        let tag = if matches!(change.source, Source::Default) {
            "待恢复默认版"
        } else {
            "待应用建议"
        };
        return actions
            .child(label(tag, TYPE_UI, WEIGHT_CONTROL, COLOR_ACTIVE))
            .child(button("guide-read", "预览", false, |s, _| {
                if let Some(file) = &s.guide.staged {
                    s.guide.screen = Some(Screen::Read(
                        String::from_utf8_lossy(&file.next).into_owned(),
                    ));
                }
            }))
            .child(button("guide-undo", "撤销", false, |s, _| {
                if !s.working {
                    s.guide.undo()
                }
            }));
    }
    actions = actions
        .child(button("guide-read", "查看", false, |s, _| {
            let page = guide::current(&s.cfg.workspace).and_then(|data| {
                let bytes = data.ok_or_else(|| anyhow!("文件不存在，可选用默认版。"))?;
                Ok(Screen::Read(String::from_utf8_lossy(&bytes).into_owned()))
            });
            s.guide.preview(page);
        }))
        .child(button("guide-reset", "恢复默认版", false, |s, _| {
            if !s.working {
                s.guide
                    .preview(Change::prepare(&s.cfg.workspace, Source::Default).map(Screen::Review))
            }
        }));
    if s.guide.proposal.is_none() {
        return actions;
    }
    col().gap(SPACE_SM).w_full().child(actions).child(
        row()
            .w_full()
            .items_center()
            .gap(SPACE_SM)
            .padding(SPACE_SM)
            .fill(c(COLOR_ACTIVE_BG))
            .radius(RADIUS_FIELD)
            .child(label("会话建议", TYPE_UI, WEIGHT_CONTROL, COLOR_ACTIVE))
            .child(space())
            .child(button("guide-review", "查看修改", false, |s, _| {
                if !s.working
                    && let Some(change) = s.guide.proposal.take()
                {
                    s.guide.preview(Ok(Screen::Review(change)))
                }
            }))
            .child(button("guide-reject", "忽略", false, |s, _| {
                s.guide.proposal = None
            })),
    )
}

fn copy_text(t: &str) -> El {
    label(
        if t.is_empty() { "（空文件）" } else { t },
        TYPE_BODY,
        WEIGHT_BODY,
        INK,
    )
    .w_full()
    .wrap()
    .selectable(true)
    .selection_color(c(COLOR_SELECTION))
}

pub(super) fn review(s: &Desktop) -> Option<El> {
    let page = s.guide.screen.as_ref()?;
    let mut content = col().w_full().gap(SPACE_SM).padding(SPACE_MD);
    let (heading, warning, submit) = match page {
        Screen::Read(doc) => {
            content = content.child(copy_text(doc));
            (
                if s.guide.staged.is_some() {
                    "待保存的 AGENTS.md"
                } else {
                    "本机 AGENTS.md"
                },
                "",
                None,
            )
        }
        Screen::Review(change) => match &change.source {
            Source::Default => {
                content = content.child(copy_text(&String::from_utf8_lossy(&change.next)));
                (
                    "AGENTS.md 默认版",
                    "回到设置并保存后，下方内容会完整替换本机文件。",
                    Some("选用默认版"),
                )
            }
            Source::Chat(edit) => {
                if !edit.before.is_empty() {
                    content = content
                        .child(label("原文", TYPE_UI, WEIGHT_CONTROL, SUB))
                        .child(copy_text(&edit.before))
                        .child(line());
                }
                let tag = if edit.before.is_empty() {
                    "追加到文末"
                } else {
                    "改为"
                };
                content = content
                    .child(label(tag, TYPE_UI, WEIGHT_CONTROL, COLOR_ACTIVE))
                    .child(copy_text(if edit.after.is_empty() {
                        "（删除原文）"
                    } else {
                        &edit.after
                    }));
                (
                    "AGENTS.md 修改建议",
                    "回到设置并保存后，将应用下方修改。",
                    Some("选用建议"),
                )
            }
        },
    };
    let mut actions = row().w_full().items_center().gap(SPACE_MD).child(button(
        "guide-cancel",
        if submit.is_some() {
            "取消"
        } else {
            "返回设置"
        },
        false,
        |s, _| s.guide.cancel_review(),
    ));
    if let Some(title) = submit {
        actions = actions
            .child(space())
            .child(button("guide-stage", title, true, |s, _| {
                if !s.working {
                    s.guide.stage()
                }
            }))
    }
    let mut pane = col()
        .key("guide-page")
        .w_full()
        .min_h(0.)
        .grow(1.)
        .px(CHAT_GUTTER)
        .py(SPACE_MD)
        .gap(SPACE_MD)
        .child(label(heading, TYPE_BODY, WEIGHT_GROUP, INK));
    if !warning.is_empty() {
        pane = pane.child(
            label(
                warning,
                TYPE_UI,
                WEIGHT_UI,
                if submit == Some("选用默认版") {
                    DANGER
                } else {
                    SUB
                },
            )
            .wrap()
            .w_full(),
        )
    }
    Some(
        pane.child(
            col()
                .key("guide-scroll")
                .w_full()
                .grow(1.)
                .min_h(0.)
                .radius(RADIUS_ROW)
                .fill(c(COLOR_RAIL))
                .border(CONTROL_STROKE, c(LINE))
                .scroll(ScrollSpec {
                    stick_bottom: false,
                })
                .child(content),
        )
        .child(actions),
    )
}
