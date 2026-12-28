use super::edit::Mode;
use super::*;

pub(super) fn key(g: &Group, id: &str) -> String {
    if !id.is_empty() {
        format!("folder-more-{id}")
    } else if g.local {
        "new".into()
    } else {
        format!("new-{}", agent_id(g))
    }
}

pub(in crate::desktop) fn add_button(s: &Desktop, g: &Group, title: &str) -> El {
    let t = Target::new(g, "");
    let hint = format!("在「{title}」新建会话、分组或项目");
    row()
        .key(key(g, ""))
        .label(&hint)
        .help(hint)
        .role("button")
        .focusable(true)
        .has_popup(rune::HasPopup::Menu)
        .expanded(s.folders.popup.as_ref() == Some(&t))
        .cursor(rune::Cursor::Pointer)
        .size(CONTROL_SMALL, CONTROL_SMALL)
        .center()
        .hover_brightness(0.65)
        .child(icon(&ADD, CONTROL_ICON).color(c(SUB)))
        .on_press(move |s: &mut Desktop| {
            if !s.working {
                s.folders.popup = Some(t.clone())
            }
        })
}

fn track(slot: &mut Option<String>, id: &str, active: bool) {
    if active {
        *slot = Some(id.into())
    } else if slot.as_deref() == Some(id) {
        *slot = None
    }
}

pub(in crate::desktop) fn folder_row(
    s: &Desktop,
    g: &Group,
    f: &Folder,
    entry: &Entry,
    width: f32,
) -> El {
    let target = Target::new(g, &f.id);
    let open = !s.folders.folded.contains(&f.id);
    let active = s.folders.popup.as_ref() == Some(&target);
    let visible = active
        || s.folders.hovered.as_ref() == Some(&f.id)
        || s.folders.focused.as_ref() == Some(&f.id);
    let left = indent(entry.depth, width);
    let focus_id = f.id.clone();
    let focus = move |s: &mut Desktop, on: bool, tx: &mut Tx| {
        track(&mut s.folders.focused, &focus_id, on && tx.focus_visible())
    };
    let id = f.id.clone();
    let project = g.projects.iter().find(|p| p.id == f.id);
    let header = branch_header(
        left,
        open,
        session_editor::glyph(s, project.map_or("folder", |p| p.icon.as_str()), SUB),
        &f.name,
    )
    .key(format!("folder-{id}"))
    .label(format!("{}，{} 个会话", f.name, entry.total))
    .on_focus_change(focus.clone())
    .on_press(move |s: &mut Desktop| {
        if !s.folders.folded.remove(&id) {
            s.folders.folded.insert(id.clone());
        }
        s.folders.remember();
    });
    let header = if let Some(p) = project {
        header.help(&p.path)
    } else if f.project {
        header
    } else {
        draggable(g, &f.id, &f.name, header)
    };
    let action = if f.project {
        "新建会话、分组或更换项目图标"
    } else {
        "分组操作"
    };
    let mut more = row()
        .key(key(g, &f.id))
        .role("button")
        .label(format!("{} · {action}", f.name))
        .help(action)
        .has_popup(rune::HasPopup::Menu)
        .expanded(active)
        .focusable(true)
        .on_focus_change(focus)
        .cursor(rune::Cursor::Pointer)
        .size(CONTROL_SMALL, CONTROL_SMALL)
        .center()
        .gap(3.)
        .radius(RADIUS_ROW)
        .hover(c(COLOR_HOVER))
        .on_press(move |s: &mut Desktop| {
            if !s.working {
                s.folders.popup = Some(target.clone())
            }
        });
    if f.project {
        more = more.child(icon(&ADD, CONTROL_ICON).color(c(SUB)))
    } else if visible {
        for _ in 0..3 {
            more = more.child(el().size(3., 3.).radius(1.5).fill(c(SUB)))
        }
    } else {
        more = more.child(
            label(entry.total.to_string(), TYPE_NOTE, WEIGHT_NOTE, QUIET)
                .max_lines(1)
                .min_w(0.)
                .shrink(),
        );
    }
    let id = f.id.clone();
    let item = row()
        .key(format!("folder-row-{id}"))
        .w_full()
        .hover_group()
        .on_hover_change(move |s: &mut Desktop, on, _| track(&mut s.folders.hovered, &id, on))
        .child(
            row()
                .w_full()
                .pr(SPACE_XS)
                .items_center()
                .radius(RADIUS_ROW)
                .group_fill(c(COLOR_HOVER))
                .child(header)
                .child(more),
        );
    drop_row(s, g, &f.id, true, left, item)
}

pub(in crate::desktop) fn move_command(s: &Desktop, t: &Target) -> El {
    let target = t.clone();
    caption::command(
        "move-session",
        session_editor::folder_icon(),
        "移动到分组",
        !s.working,
        move |s, tx| edit::open(s, tx, &target, Mode::MoveSession),
    )
}

pub(super) fn popup(s: &Desktop, g: &Group, t: &Target) -> El {
    let root = t.id.is_empty();
    let project = g
        .outline
        .as_ref()
        .and_then(|o| o.folder(&t.id))
        .is_some_and(|f| f.project);
    let anchor = key(g, &t.id);
    let mut menu = col()
        .key("folder-menu")
        .role("menu")
        .label(if root || project {
            "新建"
        } else {
            "分组操作"
        })
        .modal(true, |s: &mut Desktop| s.folders.popup = None)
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
    let create = g.create_target().map(|mut dest| {
        if !root {
            dest.folder = Some(FolderTarget {
                id: t.id.clone(),
                binding: t.binding.clone(),
            })
        }
        dest
    });
    menu = menu.child(caption::command(
        "folder-new-session",
        &CHAT,
        "新建会话",
        !s.working && create.is_some(),
        move |s, tx| {
            s.folders.popup = None;
            if let Some(target) = &create {
                s.navigate(Destination::New(target.clone()), tx)
            }
        },
    ));
    let action = |id, glyph, name, mode| {
        let target = t.clone();
        caption::command(id, glyph, name, !s.working, move |s, tx| {
            edit::open(s, tx, &target, mode)
        })
    };
    menu = menu.child(action(
        "folder-new",
        session_editor::folder_icon(),
        if root || project {
            "新建分组"
        } else {
            "新建子分组"
        },
        Mode::New,
    ));
    if root {
        let owner = t.owner.clone();
        let anchor = key(g, "");
        menu = menu.child(caption::command(
            "project-new",
            session_editor::choice("layers").2,
            "新建项目",
            !s.working,
            move |s, tx| projects::open(s, tx, &owner, &anchor),
        ));
    } else if project {
        let owner = t.owner.clone();
        let id = t.id.clone();
        let anchor = key(g, &id);
        menu = menu.child(caption::command(
            "project-change-icon",
            &EDIT,
            "更换项目图标",
            !s.working && g.projects.iter().any(|p| p.id == id),
            move |s, tx| projects::change_icon(s, tx, &owner, &id, &anchor),
        ));
    } else {
        menu = menu
            .child(line())
            .child(action("folder-rename", &EDIT, "重命名分组", Mode::Rename))
            .child(action(
                "folder-move",
                &CHEVRON_RIGHT,
                "移动分组",
                Mode::MoveFolder,
            ))
            .child(line())
            .child(action(
                "folder-dissolve",
                &RESET,
                "解散分组",
                Mode::Dissolve,
            ));
    }
    menu
}
