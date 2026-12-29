use super::*;

#[derive(Clone, Copy, PartialEq)]
pub(super) enum Mode {
    New,
    Rename,
    MoveFolder,
    MoveSession,
    Dissolve,
}

pub(super) struct Editor {
    target: Target,
    mode: Mode,
    name: TextEdit,
    destination: String,
    anchor: String,
}

pub(super) fn open(s: &mut Desktop, tx: &mut Tx, t: &Target, mode: Mode) {
    let Some((g, o)) = t.find(&s.groups) else {
        return;
    };
    let name = match mode {
        Mode::New => String::new(),
        Mode::MoveSession => locate(&s.groups, &t.id).unwrap().1.name.clone(),
        _ => o.folder(&t.id).unwrap().name.clone(),
    };
    let anchor = if mode == Mode::MoveSession {
        format!("session-more-{}", t.id)
    } else {
        menu::key(g, &t.id)
    };
    s.folders.edit = Some(Editor {
        target: t.clone(),
        mode,
        name: TextEdit::new(&name),
        destination: o.parent(&t.id).into(),
        anchor,
    });
    s.archive.menu = None;
    s.folders.popup = None;
    s.archive.issue = None;
    tx.focus(
        match mode {
            Mode::New | Mode::Rename => "folder-name",
            _ => "folder-cancel",
        },
        false,
    );
}

impl Editor {
    fn change(&self, groups: &[Group]) -> Result<Change, &'static str> {
        let (_, o) = self
            .target
            .find(groups)
            .ok_or("分组或顺序已变化，请取消后重新选择。")?;
        let id = &self.target.id;
        let name = self.name.text.trim();
        match self.mode {
            Mode::New | Mode::Rename => {
                if name.is_empty() {
                    return Err(if self.mode == Mode::New && self.name.text.is_empty() {
                        ""
                    } else {
                        "请输入分组名称。"
                    });
                }
                if !session_editor::valid_title(name) {
                    return Err("请使用 1–64 个字符的单行名称。");
                }
                let new = self.mode == Mode::New;
                let parent = if new { id.as_str() } else { o.parent(id) };
                if o.folders.iter().any(|f| {
                    !f.project && f.parent == parent && f.name == name && (new || f.id != *id)
                }) {
                    return Err("同一层已有同名分组，请换个名称。");
                }
                if new {
                    Ok(Change::CreateGroup {
                        parent: id.clone(),
                        name: name.into(),
                    })
                } else if o.folder(id).is_some_and(|f| f.name == name) {
                    Err("")
                } else {
                    Ok(Change::RenameGroup {
                        folder: id.clone(),
                        name: name.into(),
                    })
                }
            }
            Mode::Dissolve => Ok(Change::DissolveGroup { folder: id.clone() }),
            Mode::MoveFolder | Mode::MoveSession => {
                let to = &self.destination;
                if to == o.parent(id) {
                    return Err("");
                }
                if !o.allows(id, to) {
                    return Err("请选择其他分组。");
                }
                if self.mode == Mode::MoveSession {
                    Ok(Change::GroupSession {
                        session: id.clone(),
                        folder: to.clone(),
                    })
                } else if o
                    .folders
                    .iter()
                    .any(|f| !f.project && f.parent == *to && f.name == name)
                {
                    Err("目标位置已有同名分组，请先重命名。")
                } else {
                    Ok(Change::MoveGroup {
                        folder: id.clone(),
                        parent: to.clone(),
                    })
                }
            }
        }
    }
}

fn save(s: &mut Desktop) {
    if let Some(e) = &s.folders.edit
        && let Ok(change) = e.change(&s.groups)
    {
        e.target.clone().submit(s, change)
    }
}

fn destination(e: &Editor, id: &str, title: &str, depth: usize) -> El {
    let selected = e.destination == id;
    let key = id.to_owned();
    let mut line = row()
        .key(format!("destination-{key}"))
        .role("button")
        .label(if selected {
            format!("{title}，已选择")
        } else {
            title.to_string()
        })
        .cursor(rune::Cursor::Pointer)
        .focusable(true)
        .w_full()
        .h(CONTROL_NORMAL)
        .items_center()
        .gap(SPACE_SM)
        .pl(SPACE_SM + indent(depth, 330.))
        .pr(SPACE_SM)
        .radius(RADIUS_ROW)
        .fill(c(if selected { TINT } else { WHITE }))
        .hover(c(COLOR_HOVER))
        .child(
            icon(
                if key.is_empty() {
                    &MONITOR
                } else {
                    session_editor::folder_icon()
                },
                CONTROL_ICON,
            )
            .color(c(SUB)),
        )
        .child(
            label(title, TYPE_UI, WEIGHT_UI, INK)
                .grow(1.)
                .min_w(0.)
                .max_lines(1)
                .help_when_truncated(title),
        );
    if selected {
        line = line.child(icon(&CHECK, CONTROL_ICON).color(c(ACTION)))
    }
    line.on_press(move |s: &mut Desktop| {
        if let Some(e) = &mut s.folders.edit {
            e.destination.clone_from(&key)
        }
    })
}

pub(super) fn dialog(s: &Desktop, e: &Editor) -> El {
    let (title, action) = match e.mode {
        Mode::New => ("新建分组", "创建"),
        Mode::Rename => ("重命名分组", "保存"),
        Mode::MoveFolder => ("移动分组", "移动"),
        Mode::MoveSession => ("移动到分组", "移动"),
        Mode::Dissolve => ("解散分组", "解散"),
    };
    let mut card = col()
        .key("folder-card")
        .w(384.)
        .padding(SPACE_XL)
        .gap(SPACE_MD)
        .fill(c(WHITE))
        .radius(RADIUS_SOFT)
        .shadow(4., 24., Color::BLACK.alpha(0.14))
        .child(label(title, TYPE_TITLE, WEIGHT_TITLE, INK));
    let result = e.change(&s.groups);
    if let Some((g, o)) = e.target.find(&s.groups) {
        let host = agent_title(&s.groups, g);
        let id = &e.target.id;
        if matches!(e.mode, Mode::MoveFolder | Mode::MoveSession) {
            let mut choices =
                col()
                    .w_full()
                    .child(destination(e, "", &format!("{host} · 主机下"), 0));
            let mut count = 1;
            for entry in rows(g, false, &HashSet::new(), None) {
                if let Row::Folder(f) = entry.kind
                    && o.allows(id, &f.id)
                {
                    let title = if f.project {
                        format!("{} · 项目", f.name)
                    } else {
                        f.name.clone()
                    };
                    choices = choices.child(destination(e, &f.id, &title, entry.depth + 1));
                    count += 1;
                }
            }
            card = card
                .child(
                    label(
                        format!("将「{}」移至", e.name.text),
                        TYPE_UI,
                        WEIGHT_UI,
                        SUB,
                    )
                    .w_full()
                    .max_lines(1)
                    .help_when_truncated(&e.name.text),
                )
                .child(
                    col()
                        .key("folder-choices")
                        .w_full()
                        .h(count.min(6) as f32 * CONTROL_NORMAL)
                        .scroll(ScrollSpec {
                            stick_bottom: false,
                        })
                        .child(choices),
                );
        } else if e.mode == Mode::Dissolve {
            card = card.child(
                label(
                    format!(
                        "解散「{}」后，里面的会话和子分组都会移到上一级。所有聊天记录都会保留。",
                        e.name.text
                    ),
                    TYPE_UI,
                    WEIGHT_UI,
                    SUB,
                )
                .w_full()
                .wrap(),
            );
        } else {
            let parent = if e.mode == Mode::New {
                id.as_str()
            } else {
                o.parent(id)
            };
            let mut path = host;
            for folder in o.ancestors(parent).into_iter().rev() {
                path.push_str(" / ");
                path.push_str(&folder.name)
            }
            let input = text_input(&e.name, font(TYPE_BODY, WEIGHT_BODY))
                .key("folder-name")
                .label("分组名称")
                .placeholder("输入分组名称", c(QUIET))
                .color(c(INK))
                .selection_color(c(COLOR_SELECTION))
                .caret_color(c(INK))
                .min_w(0.)
                .grow(1.)
                .single_line()
                .on_edit(|s: &mut Desktop| &mut s.folders.edit.as_mut().unwrap().name)
                .on_submit(|s: &mut Desktop, _| save(s));
            card = card
                .child(
                    label(&path, TYPE_UI, WEIGHT_UI, SUB)
                        .w_full()
                        .max_lines(1)
                        .help_when_truncated(&path),
                )
                .child(
                    row()
                        .w_full()
                        .items_center()
                        .gap(SPACE_SM)
                        .px(SPACE_MD)
                        .h(CONTROL_LARGE)
                        .border(
                            CONTROL_STROKE,
                            c(if e.name.focused { INK } else { COLOR_OUTLINE }),
                        )
                        .radius(RADIUS_FIELD)
                        .child(icon(session_editor::folder_icon(), CONTROL_ICON).color(c(SUB)))
                        .child(input),
                );
        }
    }
    if let Err(problem) = &result
        && !problem.is_empty()
    {
        card = card.child(
            label(*problem, TYPE_UI, WEIGHT_UI, DANGER)
                .key("folder-problem")
                .w_full()
                .wrap(),
        );
    }
    let actions = row()
        .w_full()
        .gap(SPACE_SM)
        .items_center()
        .child(space())
        .child(button("folder-cancel", "取消", false, |s, _| {
            s.folders.edit = None
        }))
        .child(
            button("folder-save", action, true, |s, _| save(s))
                .disabled(result.is_err() || s.working),
        );
    col()
        .key("folder-dialog")
        .role("dialog")
        .label(title)
        .pin(Some(0.), Some(0.), Some(0.), Some(0.))
        .center()
        .fill(Color::BLACK.alpha(0.13))
        .modal(false, |s: &mut Desktop| s.folders.edit = None)
        .focus_return(&e.anchor)
        .child(card.child(actions))
}
