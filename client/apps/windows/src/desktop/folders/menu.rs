use super::edit::Mode;
use super::*;

pub(super) fn key(g: &Group, id: &str) -> String {
    if id.is_empty() {
        format!("host-more-{}", agent_id(g))
    } else {
        format!("folder-more-{id}")
    }
}

fn track(slot: &mut Option<String>, id: &str, active: bool) {
    if active {
        *slot = Some(id.into())
    } else if slot.as_deref() == Some(id) {
        *slot = None
    }
}

// The disclosure and the menu are siblings. Moving between them keeps the
// same row active without changing the selection or opening its children.
fn action_row(s: &Desktop, g: &Group, id: &str, title: &str, header: El, selected: bool) -> El {
    let target = Target::new(g, id);
    let button = key(g, id);
    let active = s.folders.popup.as_ref() == Some(&target);
    let visible = selected
        || active
        || s.folders.hovered.as_ref() == Some(&button)
        || s.folders.focused.as_ref() == Some(&button);
    let focus_id = button.clone();
    let focus = move |s: &mut Desktop, on: bool, tx: &mut Tx| {
        track(&mut s.folders.focused, &focus_id, on && tx.focus_visible())
    };
    let more = more_button(button.clone(), title, active, visible)
        .on_focus_change(focus.clone())
        .on_press(move |s: &mut Desktop| {
            if !s.working {
                s.folders.popup = Some(target.clone())
            }
        });
    let line = row()
        .w_full()
        .items_center()
        .pr(SPACE_XS)
        .radius(RADIUS_ROW)
        .fill(c(if selected { CHAT_NAV_FILL } else { SIDEBAR }))
        .group_fill(c(if selected { CHAT_NAV_FILL } else { COLOR_HOVER }))
        .child(header.on_focus_change(focus))
        .child(more);
    let wrapper = row()
        .w_full()
        .hover_group_pointer()
        .on_hover_change(move |s: &mut Desktop, on, _| track(&mut s.folders.hovered, &button, on));
    if id.is_empty() {
        wrapper.child(line.key(format!("agent-{}", agent_id(g))).h(CONTROL_NORMAL))
    } else {
        wrapper.key(format!("folder-row-{id}")).child(line)
    }
}

pub(in crate::desktop) fn host_row(
    s: &Desktop,
    g: &Group,
    title: &str,
    header: El,
    selected: bool,
) -> El {
    if !s.archive.showing {
        return action_row(s, g, "", title, header, selected);
    }
    // Archived host names still lead directly to status, with no creation menu.
    row()
        .key(format!("agent-{}", agent_id(g)))
        .w_full()
        .h(CONTROL_NORMAL)
        .radius(RADIUS_ROW)
        .fill(c(if selected { CHAT_NAV_FILL } else { SIDEBAR }))
        .hover(c(if selected { CHAT_NAV_FILL } else { COLOR_HOVER }))
        .child(header)
}

pub(in crate::desktop) fn folder_row(
    s: &Desktop,
    g: &Group,
    f: &Folder,
    entry: &Entry,
    width: f32,
) -> El {
    let open = !s.folders.folded.contains(&f.id);
    let left = indent(entry.depth, width);
    let id = f.id.clone();
    let project = g.projects.iter().find(|p| p.id == f.id);
    let header = branch_header(
        left,
        open,
        session_editor::glyph(s, project.map_or("folder", |p| p.icon.as_str()), SUB),
        &f.name,
    )
    .key(format!("folder-{id}"))
    .label(&f.name)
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
    let header = if !open && entry.busy {
        header.pr(SPACE_XS).child(
            spinner(TYPE_UI, SUB)
                .key(format!("folder-spinner-{}", f.id))
                .help("正在处理"),
        )
    } else {
        header
    };
    let item = action_row(s, g, &f.id, &f.name, header, !open && entry.current);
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
        .label(if root {
            "主机操作"
        } else if project {
            "项目操作"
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
    let create = g.create_target().and_then(|mut dest| {
        if !root {
            dest.folder = Some(FolderTarget {
                id: t.id.clone(),
                binding: t.binding.clone()?,
            })
        }
        Some(dest)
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
    if g.outline.is_some() {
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
    }
    if root {
        if g.outline.is_some() {
            let owner = t.owner.clone();
            let anchor = key(g, "");
            menu = menu.child(caption::command(
                "project-new",
                session_editor::choice("layers").2,
                "新建项目",
                !s.working,
                move |s, tx| projects::open(s, tx, &owner, &anchor),
            ));
        }
        let owner = t.owner.clone();
        menu = menu.child(line()).child(caption::command(
            "host-status",
            &PULSE,
            "查看主机状态",
            true,
            move |s, tx| {
                s.folders.popup = None;
                s.navigate(Destination::Host(owner.clone()), tx);
            },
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
