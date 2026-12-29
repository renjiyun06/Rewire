//! One form for creating a local session or editing an existing one.
use super::*;

fn cancel(s: &mut Desktop) {
    if !s.working {
        s.appearance = None;
    }
}

fn quick(edit: &Editor, busy: bool) -> El {
    let mut items = ICONS[..7].to_vec();
    // Keep an advanced choice visible after folding the library.
    if !items.iter().any(|i| i.0 == edit.icons.icon) && !edit.icons.icon.starts_with(photo::PREFIX)
    {
        items[6] = choice(&edit.icons.icon);
    }
    let mut line = row()
        .key(edit.key("quick"))
        .w_full()
        .items_center()
        .gap(SPACE_SM);
    for item in items {
        line = line.child(preset(&edit.icons, busy, item));
    }
    if let Some(thumbnail) = uploaded_icon(&edit.icons, busy) {
        return line.child(thumbnail);
    }
    let upload_button = row()
        .size(CONTROL_LARGE, CONTROL_LARGE)
        .role("button")
        .center()
        .radius(RADIUS_FIELD)
        .key("appearance-upload")
        .label("上传图标")
        .help("上传图片 · PNG、JPG、WebP，最大 5 MB")
        .border(CONTROL_STROKE, c(COLOR_OUTLINE))
        .fill(c(WHITE))
        .child(if edit.icons.loading() {
            spinner(CONTROL_ICON, SUB)
        } else {
            icon(&UPLOAD, CONTROL_ICON).color(c(SUB))
        });
    line.child(if busy {
        upload_button.aria_disabled(true)
    } else {
        upload_button
            .focusable(true)
            .cursor(rune::Cursor::Pointer)
            .hover(c(COLOR_HOVER))
            .on_press(upload)
    })
}
pub(in crate::desktop) fn library_toggle(key: String, expanded: bool, busy: bool) -> El {
    let title = if expanded { "收起" } else { "更多图标" };
    let item = row()
        .key(key)
        .role("button")
        .label(title)
        .h(CONTROL_SMALL)
        .items_center()
        .gap(SPACE_XS)
        .radius(RADIUS_ROW)
        .child(label(title, TYPE_UI, WEIGHT_UI, SUB))
        .child(icon(if expanded { &CHEVRON_UP } else { &CHEVRON_DOWN }, 14.).color(c(SUB)));
    if busy {
        return item.aria_disabled(true);
    }
    item.cursor(rune::Cursor::Pointer)
        .focusable(true)
        .hover(c(COLOR_HOVER))
        .on_press(|s: &mut Desktop| {
            if !s.working
                && let Some(edit) = active(s)
                && edit.loading.is_none()
            {
                edit.expanded = !edit.expanded;
            }
        })
}

pub(in crate::desktop) fn panel(s: &Desktop, e: &Editor) -> El {
    let title = e.name.text.trim();
    let job = intent(s, e);
    let busy = s.working || e.icons.loading();
    let count = title.chars().count();
    let heading_text = if e.is_new() {
        "新建会话"
    } else {
        "名称和图标"
    };
    let mut heading = row()
        .w_full()
        .items_center()
        .h(CONTROL_SMALL)
        .child(
            label(heading_text, TYPE_TITLE, WEIGHT_TITLE, INK)
                .key(e.key("title"))
                .focusable(true)
                .on_key(|s: &mut Desktop, event: &rune::KeyEvent, _| {
                    if event.key == rune::Key::Enter && event.mods == Default::default() {
                        submit(s);
                        true
                    } else {
                        false
                    }
                }),
        )
        .child(space());
    if !s.working {
        heading = heading.child(
            row()
                .key(e.key("close"))
                .role("button")
                .label("关闭")
                .help("关闭")
                .size(CONTROL_SMALL, CONTROL_SMALL)
                .center()
                .radius(RADIUS_ROW)
                .hover(c(COLOR_HOVER))
                .focusable(true)
                .cursor(rune::Cursor::Pointer)
                .child(icon(&CLOSE, CONTROL_ICON).color(c(SUB)))
                .on_press(cancel),
        );
    }
    let header = col().w_full().gap(SPACE_XS).child(heading).child(
        row()
            .w_full()
            .items_center()
            .gap(SPACE_SM)
            .child(icon(&MONITOR, CONTROL_ICON).color(c(SUB)))
            .child(
                label(e.device.clone(), TYPE_UI, WEIGHT_UI, SUB)
                    .max_lines(1)
                    .min_w(0.)
                    .shrink()
                    .help_when_truncated(e.device.clone()),
            ),
    );
    let input = if s.working {
        label(title, TYPE_BODY, WEIGHT_BODY, INK)
            .min_w(0.)
            .grow(1.)
            .max_lines(1)
    } else {
        text_input(&e.name, font(TYPE_BODY, WEIGHT_BODY))
            .key(e.name_key())
            .label("会话名称")
            .placeholder("输入会话名称", c(QUIET))
            .color(c(INK))
            .selection_color(c(COLOR_SELECTION))
            .caret_color(c(INK))
            .min_w(0.)
            .grow(1.)
            .single_line()
            .on_edit(|s: &mut Desktop| &mut s.appearance.as_mut().unwrap().name)
            .on_submit(|s: &mut Desktop, _| submit(s))
    };
    let field = col()
        .w_full()
        .gap(SPACE_SM)
        .child(
            row()
                .w_full()
                .items_center()
                .child(label("会话名称", TYPE_UI, WEIGHT_SELECTED, INK))
                .child(space())
                .child(label(
                    format!("{count} / 64"),
                    TYPE_NOTE,
                    WEIGHT_UI,
                    if count > 64 { DANGER } else { QUIET },
                )),
        )
        .child(
            row()
                .w_full()
                .items_center()
                .gap(SPACE_SM)
                .child(match job {
                    Intent::Open(t) => row()
                        .size(CONTROL_LARGE, CONTROL_LARGE)
                        .center()
                        .radius(RADIUS_FIELD)
                        .fill(c(TINT))
                        .child(glyph(s, &t.icon, INK)),
                    _ => preview(&e.icons),
                })
                .child(
                    row()
                        .key(e.key("field"))
                        .items_center()
                        .grow(1.)
                        .min_w(0.)
                        .h(CONTROL_LARGE)
                        .border(
                            CONTROL_STROKE,
                            c(if count > 64 {
                                DANGER
                            } else if e.name.focused {
                                INK
                            } else {
                                COLOR_OUTLINE
                            }),
                        )
                        .radius(RADIUS_FIELD)
                        .px(SPACE_MD)
                        .child(input),
                ),
        );
    let mut card = col()
        .key(e.key("card"))
        .w(384.)
        .padding(SPACE_XL)
        .gap(SPACE_MD)
        .fill(c(WHITE))
        .radius(RADIUS_SOFT)
        .shadow(4., 24., Color::BLACK.alpha(0.14))
        .child(header)
        .child(field);
    if let Intent::Open(t) = job {
        card = card.child(
            col()
                .key("create-match")
                .w_full()
                .gap(SPACE_XS)
                .padding(SPACE_MD)
                .fill(c(SIDEBAR))
                .radius(RADIUS_FIELD)
                .child(label(
                    if t.archived_at.is_some() {
                        "这个会话已归档，可打开查看"
                    } else {
                        "这台主机已有这个会话"
                    },
                    TYPE_UI,
                    WEIGHT_SELECTED,
                    INK,
                ))
                .child(
                    label(
                        format!("将打开「{}」，保留原图标和聊天记录。", t.name),
                        TYPE_UI,
                        WEIGHT_UI,
                        SUB,
                    )
                    .w_full()
                    .wrap(),
                ),
        );
    } else {
        let icons = if e.icons.expanded {
            library(&e.icons, busy)
        } else {
            quick(e, busy)
        };
        card = card.child(
            col()
                .w_full()
                .gap(SPACE_XS)
                .child(
                    row()
                        .items_center()
                        .w_full()
                        .child(label("会话图标", TYPE_UI, WEIGHT_SELECTED, INK))
                        .child(space())
                        .child(library_toggle(e.key("more"), e.icons.expanded, busy)),
                )
                .child(icons),
        );
    }
    let error = match job {
        Intent::Problem(reason) => Some(reason),
        _ if !s.error.is_empty() => Some(s.error.as_str()),
        Intent::Open(_) => None,
        _ => e.icons.feedback,
    };
    if let Some(message) = error {
        card = card.child(
            label(message, TYPE_UI, WEIGHT_UI, DANGER)
                .key(e.key("note"))
                .w_full()
                .wrap()
                .max_lines(2)
                .help_when_truncated(message),
        );
    }
    let (action, waiting) = if !e.is_new() {
        ("保存", "正在保存…")
    } else if matches!(job, Intent::Open(_)) {
        ("打开已有会话", "正在打开…")
    } else {
        ("创建会话", "正在创建…")
    };
    let mut actions = row()
        .w_full()
        .h(CONTROL_NORMAL)
        .items_center()
        .gap(SPACE_SM)
        .child(space());
    if s.working {
        actions = actions
            .child(spinner(CONTROL_ICON, SUB))
            .child(label(waiting, TYPE_UI, WEIGHT_UI, SUB));
    } else {
        let cancel_key = if e.is_new() {
            "create-cancel"
        } else {
            "appearance-cancel"
        };
        let submit_key = if e.is_new() {
            "create"
        } else {
            "appearance-save"
        };
        actions = actions.child(button(cancel_key, "取消", false, |s, _| cancel(s)));
        actions = actions.child(
            if busy || matches!(job, Intent::Problem(_) | Intent::Unchanged) {
                row()
                    .role("button")
                    .label(action)
                    .aria_disabled(true)
                    .h(CONTROL_NORMAL)
                    .px(SPACE_MD)
                    .center()
                    .fill(c(SIDEBAR))
                    .radius(RADIUS_ROW)
                    .child(label(action, TYPE_UI, WEIGHT_CONTROL, QUIET))
            } else {
                button(submit_key, action, true, |s, _| submit(s))
            },
        );
    }
    col()
        .key(e.key("dialog"))
        .role("dialog")
        .label(heading_text)
        .pin(Some(0.), Some(0.), Some(0.), Some(0.))
        .center()
        .fill(Color::BLACK.alpha(0.13))
        .modal(false, cancel)
        .focus_return(match &e.mode {
            Mode::Existing { .. } => "edit-appearance".to_owned(),
            Mode::New { .. } if s.sidebar_collapsed => "menu-session".to_owned(),
            Mode::New { target } => match &target.folder {
                Some(folder) => format!("folder-more-{}", folder.id),
                None => format!("host-more-{}", target.owner),
            },
        })
        .child(card.child(actions))
}
