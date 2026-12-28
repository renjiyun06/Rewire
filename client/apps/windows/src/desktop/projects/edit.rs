use super::*;

fn error<'a>(e: &'a Editor, groups: &[Group]) -> Option<&'a str> {
    let Some(g) = e.host(groups) else {
        return Some("主机连接已变化，请重新选择。");
    };
    if let Some(p) = &e.existing {
        if !e.picker.saving()
            && !g
                .projects
                .iter()
                .any(|live| live.id == p.id && live.icon_version == p.icon_version)
        {
            return Some("项目图标已在别处更新，请重新打开。");
        }
        return e.icons.feedback.or(e.picker.error.as_deref());
    }
    let title = e.name.text.trim();
    if !title.is_empty() && !session_editor::valid_title(title) {
        return Some("名称限 1–64 个单行字符。");
    }
    if g.projects.iter().any(|p| p.name == title) {
        return Some("这台主机已有同名项目，请换个名称。");
    }
    e.icons.feedback.or(e.picker.error.as_deref())
}

fn ready(e: &Editor, groups: &[Group]) -> bool {
    if e.icons.loading() || e.picker.loading.is_some() {
        return false;
    }
    let Some(g) = e.host(groups) else {
        return false;
    };
    if let Some(p) = &e.existing {
        return e.icons.icon != p.icon
            && g.projects
                .iter()
                .any(|live| live.id == p.id && live.icon_version == p.icon_version);
    }
    let title = e.name.text.trim();
    session_editor::valid_title(title)
        && !e.path.text.trim().is_empty()
        && !g.projects.iter().any(|p| p.name == title)
}
fn save(s: &mut Desktop, tx: &mut Tx) {
    if let Some(e) = &s.projects.editor
        && ready(e, &s.groups)
    {
        let icon = e.icons.icon.clone();
        let query = match &e.existing {
            Some(p) => Query::SetIcon {
                project: p.id.clone(),
                version: p.icon_version,
                icon,
            },
            None => Query::Create {
                path: e.path.text.clone(),
                name: e.name.text.trim().into(),
                icon,
            },
        };
        request(s, tx, query);
    }
}
fn go(s: &mut Desktop, tx: &mut Tx) {
    if let Some(e) = &s.projects.editor {
        request(
            s,
            tx,
            Query::Pick {
                path: e.path.text.clone(),
                offset: 0,
            },
        )
    }
}
fn cancel(s: &mut Desktop) {
    if s.projects
        .editor
        .as_ref()
        .is_some_and(|e| !e.picker.saving())
    {
        s.projects.editor = None;
    }
}

fn field(edit: &TextEdit, path: bool, disabled: bool) -> El {
    let (id, title, tip) = if path {
        ("project-path", "项目目录", "选择目录或粘贴路径")
    } else {
        ("project-name", "项目名称", "输入项目名称")
    };
    let input = text_input(edit, font(TYPE_UI, WEIGHT_UI))
        .key(id)
        .label(title)
        .placeholder(tip, c(QUIET))
        .single_line()
        .color(c(INK))
        .selection_color(c(COLOR_SELECTION))
        .caret_color(c(INK))
        .min_w(0.)
        .grow(1.)
        .disabled(disabled)
        .on_edit(move |s: &mut Desktop| {
            let e = s.projects.editor.as_mut().unwrap();
            e.picker.error = None;
            if path { &mut e.path } else { &mut e.name }
        })
        .on_submit(move |s: &mut Desktop, tx: &mut Tx| if path { go(s, tx) } else { save(s, tx) });
    row()
        .items_center()
        .h(CONTROL_LARGE)
        .min_w(0.)
        .grow(1.)
        .px(SPACE_MD)
        .radius(RADIUS_FIELD)
        .border(
            CONTROL_STROKE,
            c(if edit.focused { INK } else { COLOR_OUTLINE }),
        )
        .child(input)
}
fn icons(e: &Editor, busy: bool) -> El {
    if e.icons.expanded {
        return session_editor::library(&e.icons, busy);
    }
    let mut line = row().w_full().gap(SPACE_XS);
    let mut keys = [
        "code", "book", "layers", "terminal", "database", "globe", "palette", "box",
    ];
    let (current, _, _) = session_editor::choice(&e.icons.icon);
    if current == e.icons.icon && !keys.contains(&current) {
        keys[7] = current;
    }
    for key in keys {
        let (_, name, glyph) = session_editor::choice(key);
        let selected = key == e.icons.icon;
        line = line.child(
            row()
                .key(format!("project-icon-{key}"))
                .role("button")
                .label(name)
                .focusable(true)
                .help(name)
                .cursor(rune::Cursor::Pointer)
                .h(CONTROL_NORMAL)
                .grow(1.)
                .center()
                .radius(RADIUS_ROW)
                .fill(c(if selected { TINT } else { WHITE }))
                .hover(c(COLOR_HOVER))
                .border(
                    CONTROL_STROKE,
                    c(if selected { COLOR_OUTLINE } else { WHITE }),
                )
                .child(icon(glyph, CONTROL_ICON).color(c(if selected { INK } else { SUB })))
                .disabled(busy)
                .on_press(move |s: &mut Desktop| {
                    if let Some(e) = &mut s.projects.editor {
                        e.icons.icon = key.into();
                        e.icons.feedback = None;
                    }
                }),
        );
    }
    line.child(
        row()
            .key("project-upload")
            .role("button")
            .focusable(true)
            .label("上传图标")
            .help("PNG、JPG 或 WebP，最大 5 MB")
            .size(CONTROL_NORMAL, CONTROL_NORMAL)
            .center()
            .cursor(rune::Cursor::Pointer)
            .radius(RADIUS_ROW)
            .border(CONTROL_STROKE, c(COLOR_OUTLINE))
            .hover(c(COLOR_HOVER))
            .disabled(busy)
            .child(if e.icons.loading() {
                spinner(CONTROL_ICON, SUB)
            } else {
                icon(&UPLOAD, CONTROL_ICON).color(c(SUB))
            })
            .on_press(session_editor::upload),
    )
}

fn choices(e: &Editor) -> El {
    let p = &e.picker.page;
    let mut rows = col().w_full();
    if e.picker.loading.is_some() && !e.picker.saving() {
        rows = rows.child(
            row()
                .w_full()
                .h(CONTROL_LARGE)
                .gap(SPACE_SM)
                .items_center()
                .px(SPACE_SM)
                .child(spinner(CONTROL_ICON, SUB))
                .child(label("正在读取目录…", TYPE_UI, WEIGHT_UI, SUB)),
        );
    } else {
        if p.items.is_empty() {
            rows = rows.child(
                label(
                    if p.path.is_empty() {
                        "暂无可选目录"
                    } else {
                        "当前目录没有可选的子目录"
                    },
                    TYPE_UI,
                    WEIGHT_UI,
                    QUIET,
                )
                .padding(SPACE_SM),
            )
        }
        for (i, (name, _)) in p.items.iter().enumerate() {
            let path = p.child(name);
            rows = rows.child(
                row()
                    .key(format!("project-choice-{i}"))
                    .role("button")
                    .label(name)
                    .help(&path)
                    .disabled(e.picker.saving())
                    .focusable(true)
                    .cursor(rune::Cursor::Pointer)
                    .h(CONTROL_NORMAL)
                    .w_full()
                    .px(SPACE_SM)
                    .items_center()
                    .gap(SPACE_SM)
                    .radius(RADIUS_ROW)
                    .hover(c(COLOR_HOVER))
                    .child(icon(session_editor::folder_icon(), CONTROL_ICON).color(c(SUB)))
                    .child(
                        label(name, TYPE_UI, WEIGHT_UI, INK)
                            .grow(1.)
                            .min_w(0.)
                            .max_lines(1)
                            .help_when_truncated(name),
                    )
                    .child(icon(&CHEVRON_RIGHT, TYPE_NOTE).color(c(SUB)))
                    .on_press(move |s: &mut Desktop, tx: &mut Tx| {
                        request(
                            s,
                            tx,
                            Query::Pick {
                                path: path.clone(),
                                offset: 0,
                            },
                        )
                    }),
            );
        }
        if let Some(offset) = p.next {
            let path = p.path.clone();
            rows = rows.child(button(
                "project-more",
                "加载更多目录",
                false,
                move |s, tx| {
                    request(
                        s,
                        tx,
                        Query::Pick {
                            path: path.clone(),
                            offset,
                        },
                    )
                },
            ))
        }
    }
    col()
        .w_full()
        .h(126.)
        .padding(SPACE_XS)
        .radius(RADIUS_FIELD)
        .border(CONTROL_STROKE, c(LINE))
        .child(
            col()
                .key(format!("project-choices-{}", p.path))
                .w_full()
                .grow(1.)
                .min_h(0.)
                .scroll(ScrollSpec {
                    stick_bottom: false,
                })
                .child(rows),
        )
}

pub(in crate::desktop) fn dialog(s: &Desktop, (width, height): (f32, f32)) -> Option<El> {
    let e = s.projects.editor.as_ref()?;
    let busy = e.picker.loading.is_some();
    let saving = e.picker.saving();
    let editing = e.existing.is_some();
    let title = if editing {
        "更换项目图标"
    } else {
        "新建项目"
    };
    let icon_busy = s.working || saving || e.icons.loading();
    let problem = error(e, &s.groups);
    let note = problem.unwrap_or(if editing {
        ""
    } else {
        "浏览当前目录和子目录，仅显示名称和类型。"
    });
    let parent = e.picker.page.parent.clone();
    let back = row()
        .key("project-up")
        .role("button")
        .label("上一级")
        .help("上一级")
        .focusable(true)
        .cursor(rune::Cursor::Pointer)
        .center()
        .size(CONTROL_NORMAL, CONTROL_NORMAL)
        .radius(RADIUS_ROW)
        .border(CONTROL_STROKE, c(COLOR_OUTLINE))
        .hover(c(COLOR_HOVER))
        .child(icon(&CHEVRON_UP, CONTROL_ICON).color(c(SUB)))
        .disabled(busy || e.picker.page.path.is_empty())
        .on_press(move |s: &mut Desktop, tx: &mut Tx| {
            request(
                s,
                tx,
                Query::Pick {
                    path: parent.clone(),
                    offset: 0,
                },
            )
        });
    let mut body = col().w_full().gap(SPACE_SM).pr(SPACE_SM);
    if !editing {
        body = body.child(label("项目名称", TYPE_NOTE, WEIGHT_NOTE, SUB));
    }
    let identity = if editing {
        label(&e.name.text, TYPE_BODY, WEIGHT_SELECTED, INK)
            .min_w(0.)
            .grow(1.)
            .max_lines(1)
            .help_when_truncated(&e.name.text)
    } else {
        field(&e.name, false, saving)
    };
    body = body
        .child(
            row()
                .w_full()
                .items_center()
                .gap(SPACE_SM)
                .h(CONTROL_LARGE)
                .child(session_editor::preview(&e.icons))
                .child(identity),
        )
        .child(
            row()
                .w_full()
                .items_center()
                .child(label("项目图标", TYPE_NOTE, WEIGHT_NOTE, SUB))
                .child(space())
                .child(session_editor::library_toggle(
                    "project-toggle-icons".into(),
                    e.icons.expanded,
                    icon_busy,
                )),
        )
        .child(icons(e, icon_busy));
    if !editing {
        body = body
            .child(label("项目目录", TYPE_NOTE, WEIGHT_NOTE, SUB))
            .child(
                row()
                    .h(CONTROL_LARGE)
                    .items_center()
                    .w_full()
                    .gap(SPACE_SM)
                    .child(back)
                    .child(field(&e.path, true, busy))
                    .child(button("project-go", "前往", false, go).disabled(busy)),
            )
            .child(choices(e));
    }
    // The title and action row stay outside the scroll area at small window heights.
    let content = col()
        .key("project-body")
        .w_full()
        .max_h((height - 180.).max(96.))
        .scroll(ScrollSpec {
            stick_bottom: false,
        })
        .child(body);
    let card = col()
        .key("project-card")
        .w((width - SPACE_XL).min(440.))
        .padding(SPACE_XL)
        .gap(SPACE_SM)
        .fill(c(WHITE))
        .radius(RADIUS_SOFT)
        .shadow(4., 24., Color::BLACK.alpha(0.14))
        .child(label(title, TYPE_TITLE, WEIGHT_TITLE, INK))
        .child(
            label(&e.host, TYPE_UI, WEIGHT_UI, SUB)
                .w_full()
                .max_lines(1)
                .help_when_truncated(&e.host),
        )
        .child(content)
        .child(
            label(
                note,
                TYPE_NOTE,
                WEIGHT_NOTE,
                if problem.is_some() { DANGER } else { SUB },
            )
            .w_full()
            .max_lines(1)
            .help_when_truncated(note),
        )
        .child(
            row()
                .w_full()
                .items_center()
                .gap(SPACE_SM)
                .child(space())
                .child(button("project-cancel", "取消", false, |s, _| cancel(s)).disabled(saving))
                .child(
                    button(
                        "project-save",
                        match (editing, saving) {
                            (true, true) => "正在保存…",
                            (true, false) => "保存",
                            (false, true) => "正在创建…",
                            (false, false) => "创建项目",
                        },
                        true,
                        save,
                    )
                    .disabled(!ready(e, &s.groups)),
                ),
        );
    Some(
        col()
            .key("project-dialog")
            .role("dialog")
            .label(title)
            .pin(Some(0.), Some(0.), Some(0.), Some(0.))
            .center()
            .fill(Color::BLACK.alpha(0.13))
            .modal(false, cancel)
            .focus_return(&e.anchor)
            .child(card),
    )
}
