use super::*;

pub(in crate::desktop) fn append_files(
    s: &Desktop,
    g: &Group,
    width: f32,
    section: El,
    project: &Project,
) -> El {
    let root = Branch {
        owner: agent_id(g).into(),
        binding: g.project_binding.clone().unwrap_or_default(),
        project: project.id.clone(),
        parts: vec![],
    };
    directory(s, g, width, section, &root, project)
}

fn directory(s: &Desktop, g: &Group, width: f32, mut section: El, b: &Branch, p: &Project) -> El {
    let root = b.parts.is_empty();
    let grouped = g.outline.as_ref().is_some_and(|o| o.project_groups);
    let depth = b.parts.len() + usize::from(grouped);
    let title = b
        .parts
        .last()
        .map_or(if grouped { "项目文件" } else { &p.name }, String::as_str);
    let read = s.projects.branches.get(b);
    let open = read.is_some();
    let key = b.key();
    let target = b.clone();
    let glyph = session_editor::glyph(s, if root && !grouped { &p.icon } else { "folder" }, SUB);
    let mut toggle = folders::branch_header(folders::indent(depth, width), open, glyph, title)
        .key(&key)
        .label(title)
        .help(if root {
            format!("只读 · {}", p.path)
        } else {
            title.to_string()
        })
        .on_press(move |s: &mut Desktop, tx: &mut Tx| {
            if open {
                s.projects
                    .branches
                    .retain(|branch, _| !branch.inside(&target))
            } else {
                expand(s, tx, &target, 0)
            }
        });
    if root && g.project_binding.is_none() {
        toggle = toggle.child(label(
            if g.agent_version.is_some() || g.ready {
                "需升级"
            } else {
                "离线"
            },
            TYPE_NOTE,
            WEIGHT_NOTE,
            QUIET,
        ));
    }
    let mut line = row()
        .w_full()
        .pr(SPACE_XS)
        .items_center()
        .radius(RADIUS_ROW)
        .hover(c(COLOR_HOVER))
        .child(toggle);
    if let Some(r) = read {
        let target = b.clone();
        if r.loading.is_some() {
            line = line.child(spinner(13., QUIET));
        } else {
            line = line.child(
                row()
                    .key(format!("refresh-{key}"))
                    .role("button")
                    .label(format!("刷新 {title}"))
                    .help("刷新目录")
                    .focusable(true)
                    .cursor(rune::Cursor::Pointer)
                    .size(CONTROL_SMALL, CONTROL_SMALL)
                    .center()
                    .radius(RADIUS_ROW)
                    .hover(c(TINT))
                    .child(icon(&RESET, TYPE_UI).color(c(QUIET)))
                    .on_press(move |s: &mut Desktop, tx: &mut Tx| expand(s, tx, &target, 0)),
            );
        }
    }
    section = section.child(line);
    let Some(r) = read else { return section };
    let inset = folders::indent(depth + 1, width) + folders::ICON_INSET;
    for (name, kind) in &r.page.items {
        if *kind == Kind::Dir {
            section = directory(s, g, width, section, &b.child(name), p);
        } else {
            let link = *kind == Kind::Link;
            let file = b.child(name);
            let route = external::route(name);
            let local = route.filter(|_| g.local);
            let download = !g.local && g.project_download;
            let preview = !link
                && g.project_read
                && (download || local.is_some())
                && route != Some(external::Open::Direct);
            let description = if download {
                format!("下载原件 · {name}")
            } else if let Some(how) = local {
                let lower = name.to_ascii_lowercase();
                let mode = if lower.ends_with(".ppsx") || lower.ends_with(".pps") {
                    "用本机应用放映只读副本"
                } else {
                    how.label()
                };
                format!("{mode} · {name}")
            } else {
                format!("预览 {name}")
            };
            let chosen = !link && s.projects.file.as_ref().is_some_and(|v| v.file == file);
            let mut leaf = row()
                .h(CHAT_NAV_HEIGHT)
                .w_full()
                .items_center()
                .pl(inset)
                .pr(SPACE_SM)
                .gap(SPACE_SM)
                .child(if link {
                    session_editor::glyph(s, "link", SUB)
                } else {
                    icon(composer::file_icon(name), CONTROL_ICON).color(c(SUB))
                })
                .child(
                    label(
                        name,
                        TYPE_UI,
                        if chosen { WEIGHT_SELECTED } else { WEIGHT_UI },
                        if chosen { INK } else { SUB },
                    )
                    .grow(1.)
                    .min_w(0.)
                    .max_lines(1)
                    .help(if link {
                        format!("{name} · 链接或特殊文件，无法展开")
                    } else if local.is_some() || download {
                        description.clone()
                    } else {
                        name.clone()
                    }),
                );
            if !link {
                let target = file.clone();
                leaf = leaf
                    .key(format!("file-{}", file.key()))
                    .role("button")
                    .label(description)
                    .a11y_selected(chosen)
                    .focusable(true)
                    .radius(RADIUS_ROW)
                    .cursor(rune::Cursor::Pointer)
                    .on_press(move |s: &mut Desktop, tx: &mut Tx| {
                        if download {
                            download::choose(s, tx, target.clone())
                        } else if let Some(how) = local {
                            external::open(s, tx, target.clone(), how)
                        } else {
                            s.navigate(Destination::File(target.clone()), tx)
                        }
                    });
                leaf = if chosen {
                    leaf.fill(c(TINT))
                } else {
                    leaf.hover(c(COLOR_HOVER))
                };
            }
            if preview {
                let eye = row()
                    .key(format!("preview-{}", file.key()))
                    .role("button")
                    .label(format!("预览 {name}"))
                    .help("只读预览")
                    .focusable(true)
                    .cursor(rune::Cursor::Pointer)
                    .size(CONTROL_SMALL, CONTROL_SMALL)
                    .center()
                    .radius(RADIUS_ROW)
                    .hover(c(TINT))
                    .child(icon(&SHOW_PASSWORD, TYPE_UI).color(c(QUIET)))
                    .on_press(move |s: &mut Desktop, tx: &mut Tx| {
                        s.navigate(Destination::File(file.clone()), tx)
                    });
                leaf = row()
                    .w_full()
                    .pr(SPACE_XS)
                    .items_center()
                    .child(leaf.min_w(0.).shrink())
                    .child(eye);
            }
            section = section.child(leaf);
        }
    }
    if r.loading.is_some() {
        return section;
    }
    let note = r.error.as_deref().or_else(|| {
        if r.page.skipped {
            Some("部分条目无法显示")
        } else if r.page.items.is_empty() {
            Some("空目录")
        } else {
            None
        }
    });
    if let Some(t) = note {
        section = section.child(
            label(t, TYPE_NOTE, WEIGHT_NOTE, QUIET)
                .w_full()
                .pl(inset)
                .pr(SPACE_SM)
                .py(SPACE_XS)
                .wrap(),
        );
    }
    if r.error.is_some() || r.page.next.is_some() {
        let title = if r.error.is_some() {
            "重试"
        } else {
            "加载更多"
        };
        let offset = r.page.next.unwrap_or(0);
        let target = b.clone();
        section = section.child(
            row()
                .key(format!("more-{key}"))
                .label(title)
                .role("button")
                .focusable(true)
                .cursor(rune::Cursor::Pointer)
                .w_full()
                .h(CONTROL_SMALL)
                .radius(RADIUS_ROW)
                .hover(c(COLOR_HOVER))
                .items_center()
                .pl(inset)
                .child(label(title, TYPE_NOTE, WEIGHT_UI, INK))
                .on_press(move |s: &mut Desktop, tx: &mut Tx| expand(s, tx, &target, offset)),
        );
    }
    section
}
