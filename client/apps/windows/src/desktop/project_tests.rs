use super::activity_tests::{press, rect, settle};
use crate::wire::projects::{Kind, Listing, Project, Query, Reply};
use rune::{Env, Runtime};

#[test]
fn file_types_match_web_names_and_longest_suffix() {
    for (name, expected) in [
        ("app.Js", "javascript"),
        ("类型.ts", "typescript"),
        ("app.d.TS", "typescript-def"),
        ("View.tsx", "react_ts"),
        ("Main.java", "java"),
        ("手册.md", "markdown"),
        ("README.md", "readme"),
        ("package.json", "nodejs"),
        ("tsconfig.json", "tsconfig"),
        ("Dockerfile", "docker"),
        (".gitignore", "git"),
        ("data.json", "json"),
        ("表格.XLSX", "table"),
        ("archive.tar.gz", "zip"),
    ] {
        let icon = composer::file_icon(name);
        assert_eq!(icon.name, format!("file-icon-{expected}"), "{name}");
        assert!(icon.view_box().is_some());
    }
    for unknown in ["file.weirdext", "unknown", "file.js."] {
        assert_eq!(composer::file_icon(unknown).name, FILE.name);
    }
}

#[test]
fn project_thumbnails_follow_the_directory_cache() {
    let (mut s, _rx) = fixture();
    let mut event = sample(true);
    let photo = format!("rgba36:{}", "/".repeat(6912));
    if let Event::Chat(page, _, _) = &mut event {
        page.groups[1].projects.push(Project {
            icon_version: 0,
            id: "p".into(),
            name: "上传图标".into(),
            icon: photo.clone(),
            path: "/demo".into(),
        });
    }
    s.receive(event);
    assert!(s.session_images.contains_key(&photo));
    s.receive(sample(true));
    assert!(!s.session_images.contains_key(&photo));
}

fn sample(connected: bool) -> Event {
    let mut event = update(Some("a"), true);
    if let Event::Chat(page, _, _) = &mut event {
        let g = &mut page.groups[1];
        g.outline = Some(
            serde_json::from_value(
                serde_json::json!({"binding":"v1","projectGroups":true,"folders":[],"members":{}}),
            )
            .unwrap(),
        );
        g.project_binding = connected.then(|| "server-B".into());
    }
    event
}

fn complete(rt: &mut Runtime<Desktop>, reply: Reply) -> Query {
    let mut q = None;
    rt.update(|s, tx| q = Some(projects::complete_fixture(s, tx, reply)));
    settle(rt);
    q.unwrap()
}

fn page(path: &str, items: &[(&str, Kind)]) -> Reply {
    Reply::Page(Listing {
        path: path.into(),
        separator: "/".into(),
        items: items.iter().map(|(n, k)| (n.to_string(), *k)).collect(),
        ..Default::default()
    })
}

#[test]
fn remote_picker_creates_a_project_and_expands_without_switching_chats() {
    for scale in [1., 1.25, 2.] {
        let (mut s, rx) = fixture();
        s.receive(sample(true));
        s.draft = TextEdit::new("草稿");
        let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, scale));
        settle(&mut rt);
        press(&mut rt, "host-more-b");
        press(&mut rt, "project-new");
        assert!(rect(&rt, "project-dialog").is_some());
        let bounds = rect(&rt, "project-card").unwrap();
        assert!(
            bounds[1] >= 0. && bounds[1] + bounds[3] <= 535.5,
            "{bounds:?}"
        );
        assert!(
            matches!(complete(&mut rt,page("",&[("/work",Kind::Dir)])), Query::Pick{path,..} if path.is_empty())
        );
        press(&mut rt, "project-name");
        rt.paste(" 设计 ");
        press(&mut rt, "project-icon-book");
        press(&mut rt, "project-choice-0");
        assert!(
            matches!(complete(&mut rt,page("/work",&[("ui",Kind::Dir)])),Query::Pick{path,..} if path=="/work")
        );
        press(&mut rt, "project-choice-0");
        assert!(
            matches!(complete(&mut rt,page("/work/ui",&[])),Query::Pick{path,..} if path=="/work/ui")
        );
        press(&mut rt, "project-save");
        let item = Project {
            icon_version: 0,
            id: "p".into(),
            name: "设计".into(),
            icon: "book".into(),
            path: "/work/ui".into(),
        };
        assert!(
            matches!(complete(&mut rt,Reply::Created(item)),Query::Create{path,icon,name}
            if path=="/work/ui" && name=="设计" && icon=="book")
        );
        assert!(matches!(rx.try_recv(), Ok(Action::Refresh)));
        assert!(
            matches!(complete(&mut rt,page("",&[("src",Kind::Dir),("notes.txt",Kind::File)])),Query::List{parts,..} if parts.is_empty())
        );
        assert_eq!(rt.state.groups[1].projects.len(), 1);
        assert!(rect(&rt, "folder-p").is_some());
        let y = |key| rect(&rt, key).unwrap()[1];
        assert!(y("folder-p") < y("project-p-") && y("project-p-") < y("project-p-src"));
        assert!(rt.state.groups[0].projects.is_empty());
        assert!(rect(&rt, "project-p-notes.txt").is_none());
        press(&mut rt, "project-p-src");
        assert!(
            matches!(complete(&mut rt,page("",&[("app",Kind::Dir)])),Query::List{parts,..} if parts==["src"])
        );
        assert!(rect(&rt, "project-p-src/app").is_some());
        let title_x = |name| {
            rt.elements()
                .into_iter()
                .find(|el| el.text.as_deref() == Some(name))
                .unwrap()
                .rect[0]
        };
        assert!(title_x("项目文件") < title_x("src"));
        assert!(title_x("src") < title_x("app"));
        press(&mut rt, "project-p-src");
        assert!(rect(&rt, "project-p-src/app").is_none());
        press(&mut rt, "refresh-project-p-");
        complete(&mut rt, page("", &[]));
        assert!(rect(&rt, "project-p-src").is_none());
        assert_eq!(rt.state.selected, "a");
        assert_eq!(rt.state.draft.text, "草稿");
        assert!(rx.try_recv().is_err());
    }
}

#[test]
fn project_menu_protects_root_and_folds_files_with_sessions() {
    use crate::wire::Change;
    for create in [true, false] {
        let (mut s, rx) = fixture();
        s.receive(sample(true));
        s.draft = TextEdit::new("保留草稿");
        let g = &mut s.groups[1];
        g.projects.push(Project {
            icon_version: 0,
            id: "p".into(),
            name: "工作台".into(),
            icon: "book".into(),
            path: "/demo".into(),
        });
        g.outline = Some(
            serde_json::from_value(serde_json::json!({
                "binding":"v1","projectGroups":true,"folders":[
                    {"id":"p","parent":"","name":"工作台","project":true},
                    {"id":"n","parent":"p","name":"研发讨论"}],
                "members":{"b":"n"}
            }))
            .unwrap(),
        );
        let mut rt = Runtime::new(s, view, (740., 585.), Env::new(true, 1.25));
        settle(&mut rt);
        let y = |key| rect(&rt, key).unwrap()[1];
        assert!(
            y("folder-p") < y("folder-n")
                && y("folder-n") < y("item-b")
                && y("item-b") < y("project-p-")
        );
        press(&mut rt, "folder-p");
        for row in ["folder-n", "item-b", "project-p-"] {
            assert!(rect(&rt, row).is_none());
        }
        press(&mut rt, "folder-more-p");
        assert!(rect(&rt, "project-change-icon").is_some());
        for key in [
            "folder-move",
            "folder-dissolve",
            "folder-rename",
            "project-new",
            "host-status",
        ] {
            assert!(rect(&rt, key).is_none());
        }
        if create {
            press(&mut rt, "folder-new-session");
            press(&mut rt, "create");
            let Action::CreateSession { target, .. } = rx.try_recv().unwrap() else {
                panic!()
            };
            assert_eq!(target.remote_binding.as_deref(), Some("remote-b"));
            let f = target.folder.unwrap();
            assert_eq!((f.id.as_str(), f.binding.as_str()), ("p", "v1"));
        } else {
            press(&mut rt, "folder-new");
            press(&mut rt, "folder-name");
            rt.paste("初稿");
            settle(&mut rt);
            press(&mut rt, "folder-save");
            assert!(
                matches!(rx.try_recv(), Ok(Action::Organize(r)) if r.owner=="b" &&
                matches!(&r.change, Change::CreateGroup{parent,name} if parent=="p" && name=="初稿"))
            );
        }
        assert_eq!(rt.state.selected, "a");
        assert_eq!(rt.state.draft.text, "保留草稿");
        assert!(rx.try_recv().is_err());
    }
}

#[test]
fn expanded_project_picker_scrolls_but_keeps_actions_in_place() {
    for scale in [1., 1.25, 2.] {
        let (mut s, _rx) = fixture();
        s.receive(sample(true));
        let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, scale));
        settle(&mut rt);
        press(&mut rt, "host-more-b");
        press(&mut rt, "project-new");
        complete(&mut rt, page("/work", &[("src", Kind::Dir)]));
        press(&mut rt, "project-name");
        rt.paste("图标示例");
        press(&mut rt, "project-toggle-icons");
        press(&mut rt, "appearance-group-2");
        press(&mut rt, "appearance-icon-rocket");
        let card = rect(&rt, "project-card").unwrap();
        let save = rect(&rt, "project-save").unwrap();
        assert!(card[1] >= 0. && card[1] + card[3] <= 535.5, "{card:?}");
        let [x, y, _, _] = rect(&rt, "project-body").unwrap();
        let icon_y = rect(&rt, "project-toggle-icons").unwrap()[1];
        rt.wheel_xy(x + 20., y + 48., 0., -220.);
        settle(&mut rt);
        assert!(rect(&rt, "project-toggle-icons").is_none_or(|r| r[1] < icon_y));
        assert_eq!(rect(&rt, "project-save"), Some(save));
        press(&mut rt, "project-save");
        let made = Project {
            id: "p".into(),
            name: "图标示例".into(),
            icon: "rocket".into(),
            icon_version: 0,
            path: "/work".into(),
        };
        assert!(
            matches!(complete(&mut rt,Reply::Created(made)), Query::Create{icon,..} if icon=="rocket")
        );
    }
}

#[test]
fn offline_project_icon_upload_uses_outline_without_opening_files() {
    let (mut s, rx) = fixture();
    s.receive(sample(false));
    s.draft = TextEdit::new("保留草稿");
    let g = &mut s.groups[1];
    let project = Project {
        id: "p".into(),
        name: "设计".into(),
        icon: "book".into(),
        icon_version: 4,
        path: "/demo".into(),
    };
    g.projects.push(project.clone());
    g.outline
        .as_mut()
        .unwrap()
        .folders
        .push(crate::wire::Folder {
            id: "p".into(),
            name: "设计".into(),
            parent: String::new(),
            project: true,
        });
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.25));
    settle(&mut rt);
    press(&mut rt, "folder-more-p");
    press(&mut rt, "project-change-icon");
    assert!(rect(&rt, "project-path").is_none());
    press(&mut rt, "appearance-icon-star");
    press(&mut rt, "project-cancel");
    assert_eq!(rt.state.groups[1].projects[0], project);
    press(&mut rt, "folder-more-p");
    press(&mut rt, "project-change-icon");
    press(&mut rt, "appearance-upload");
    let dialog = &rt.file_dialog().unwrap().1;
    assert!(!dialog.add_to_recent);
    assert_eq!(dialog.title.as_str(), "选择项目图标");
    rt.resolve_file_dialog(Some(
        std::path::Path::new(env!("CARGO_MANIFEST_DIR"))
            .ancestors()
            .nth(2)
            .unwrap()
            .join("assets/rewire.png"),
    ))
    .unwrap();
    // Rune dispatches the picker callback on the next frame.
    settle(&mut rt);
    for _ in 0..200 {
        let mut done = false;
        rt.update(|s, tx| done = session_editor::poll(s, tx));
        if done {
            break;
        }
        std::thread::sleep(std::time::Duration::from_millis(5));
    }
    settle(&mut rt);
    assert_eq!(rt.state.projects.icons_mut().unwrap().feedback, None);
    let photo = rt.state.projects.icons_mut().unwrap().icon.clone();
    assert!(photo.starts_with("rgba36:") && photo.len() == 6919);
    press(&mut rt, "project-save");
    let updated = Project {
        icon: photo.clone(),
        icon_version: 5,
        ..project
    };
    assert!(
        matches!(complete(&mut rt,Reply::IconChanged(updated.clone())),
        Query::SetIcon{project,version:4,icon} if project=="p" && icon==photo)
    );
    assert_eq!(rt.state.groups[1].projects[0], updated);
    assert!(rt.state.session_images.contains_key(&photo));
    assert_eq!(rt.state.draft.text, "保留草稿");
    assert!(matches!(rx.try_recv(), Ok(Action::Refresh)) && rx.try_recv().is_err());
}

#[test]
fn project_and_group_icons_and_titles_share_columns_at_each_depth() {
    for (width, scale) in [(664., 1.), (740., 1.25), (940., 2.)] {
        let (mut s, _rx) = fixture();
        s.receive(sample(true));
        let g = &mut s.groups[1];
        g.sessions[0].name = "普通会话".into();
        g.outline = Some(
            serde_json::from_value(serde_json::json!({
                "binding":"v1","folders":[
                    {"id":"f","parent":"","name":"会话分组"},
                    {"id":"n","parent":"f","name":"嵌套分组"}],
                "members":{}
            }))
            .unwrap(),
        );
        g.projects.push(Project {
            icon_version: 0,
            id: "p".into(),
            name: "目录项目".into(),
            icon: "book".into(),
            path: "/demo".into(),
        });
        let mut rt = Runtime::new(s, view, (width, 610.), Env::new(true, scale));
        settle(&mut rt);
        let columns = |rt: &Runtime<Desktop>, title: &str| {
            let elements = rt.elements();
            let [x, y, _, h] = elements
                .iter()
                .find(|e| e.text.as_deref() == Some(title))
                .unwrap()
                .rect;
            let glyph = elements
                .iter()
                .find(|e| {
                    let [left, top, w, height] = e.rect;
                    left < x
                        && (w - CONTROL_ICON).abs() < 0.6
                        && (height - CONTROL_ICON).abs() < 0.6
                        && (top + height / 2. - y - h / 2.).abs() < 1.
                })
                .unwrap_or_else(|| panic!("missing icon for {title} at {x}, {y}"));
            (glyph.rect[0], x)
        };
        let base = columns(&rt, "普通会话");
        assert_eq!(columns(&rt, "会话分组"), base);
        assert_eq!(columns(&rt, "目录项目"), base);
        press(&mut rt, "project-p-");
        complete(
            &mut rt,
            page(
                "",
                &[
                    ("子目录", Kind::Dir),
                    ("表格.XLSX", Kind::File),
                    ("快捷方式", Kind::Link),
                ],
            ),
        );
        assert_eq!(columns(&rt, "目录项目"), base);
        let nested = columns(&rt, "嵌套分组");
        assert!(nested.0 > base.0);
        for title in ["子目录", "表格.XLSX", "快捷方式"] {
            assert_eq!(columns(&rt, title), nested);
        }
        press(&mut rt, "folder-f");
        press(&mut rt, "project-p-");
        assert_eq!(columns(&rt, "会话分组"), base);
        assert_eq!(columns(&rt, "目录项目"), base);
    }
}

#[test]
fn windows_picker_can_change_drives_and_join_a_drive_root() {
    let (mut s, _rx) = fixture();
    s.receive(sample(true));
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    let listing = |path: &str, names: &[&str]| {
        Reply::Page(Listing {
            path: path.into(),
            separator: "\\".into(),
            items: names
                .iter()
                .map(|name| (name.to_string(), Kind::Dir))
                .collect(),
            ..Default::default()
        })
    };
    settle(&mut rt);
    press(&mut rt, "host-more-b");
    press(&mut rt, "project-new");
    let drives = || listing("", &[r"C:\", r"D:\"]);
    assert!(matches!(complete(&mut rt, drives()), Query::Pick {path,..} if path.is_empty()));
    press(&mut rt, "project-choice-0");
    assert!(
        matches!(complete(&mut rt, listing(r"C:\", &[])), Query::Pick{path,..} if path == r"C:\")
    );
    press(&mut rt, "project-up");
    assert!(matches!(complete(&mut rt, drives()), Query::Pick{path,..} if path.is_empty()));
    press(&mut rt, "project-choice-1");
    assert!(
        matches!(complete(&mut rt, listing(r"D:\", &["工作区"])), Query::Pick{path,..} if path == r"D:\")
    );
    press(&mut rt, "project-choice-0");
    assert!(
        matches!(complete(&mut rt, listing(r"D:\工作区", &[])), Query::Pick{path,..} if path == r"D:\工作区")
    );
}

#[test]
fn old_nodes_and_reconnects_do_not_redirect_directory_requests() {
    let (mut s, rx) = fixture();
    s.receive(sample(false));
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    settle(&mut rt);
    press(&mut rt, "host-more-b");
    press(&mut rt, "project-new");
    assert!(rt.state.archive.issue.as_deref().unwrap().contains("升级"));
    rt.update(|s, tx| s.receive_directory(sample(true), tx));
    settle(&mut rt);
    press(&mut rt, "host-more-b");
    press(&mut rt, "project-new");
    rt.update(|s, tx| s.receive_directory(sample(false), tx));
    complete(&mut rt, page("", &[("/work", Kind::Dir)]));
    assert!(rect(&rt, "project-choice-0").is_none());
    press(&mut rt, "project-cancel");
    assert!(!rt.state.projects.editing() && rx.try_recv().is_err());
}

#[test]
fn file_viewer_switches_markdown_and_source_and_drops_a_stale_binding() {
    let (mut s, rx) = fixture();
    let mut event = sample(true);
    if let Event::Chat(page, _, _) = &mut event {
        page.groups[1].project_read = true;
    }
    s.receive(event);
    s.draft = TextEdit::new("草稿不变");
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.25));
    settle(&mut rt);
    press(&mut rt, "host-more-b");
    press(&mut rt, "project-new");
    complete(&mut rt, page("/work", &[]));
    press(&mut rt, "project-name");
    rt.paste("文档");
    settle(&mut rt);
    press(&mut rt, "project-save");
    complete(
        &mut rt,
        Reply::Created(Project {
            icon_version: 0,
            id: "p".into(),
            name: "文档".into(),
            icon: "book".into(),
            path: "/work".into(),
        }),
    );
    complete(
        &mut rt,
        page(
            "",
            &[
                ("README.md", Kind::File),
                ("a.rs", Kind::File),
                ("link", Kind::Link),
            ],
        ),
    );
    assert!(matches!(rx.try_recv(), Ok(Action::Refresh)));
    assert!(rect(&rt, "file-project-p-link").is_none());
    let top = rect(&rt, "top").unwrap();
    let divider = rect(&rt, "header-divider").unwrap();
    let panel = rect(&rt, "main-panel").unwrap();
    let check_layout = |rt: &Runtime<Desktop>, body: &str| {
        assert_eq!(rect(rt, "top"), Some(top));
        assert_eq!(rect(rt, "header-divider"), Some(divider));
        assert_eq!(top[3], CHAT_HEADER);
        assert!(!rt.state.in_chat() && !rt.state.can_send());
        assert!(rect(rt, "compose").is_none() && rect(rt, "file-overlay").is_none());
        assert!(rect(rt, "file-project-p-a.rs").is_some());
        let [x, y, w, h] = rect(rt, body).unwrap();
        assert!((x - panel[0]).abs() < 1. && (w - panel[2]).abs() < 1.);
        assert!((y - divider[1] - divider[3]).abs() < 1.);
        assert!((y + h - panel[1] - panel[3]).abs() < 1.);
        for key in ["file-name", "file-refresh", "file-close"] {
            let [x, y, w, h] = rect(rt, key).unwrap();
            assert!(x >= panel[0] && x + w <= panel[0] + panel[2] + 1.);
            assert!(y >= top[1] && y + h <= top[1] + top[3] + 1.);
        }
        assert!(
            !rt.elements()
                .iter()
                .any(|e| matches!(e.text.as_deref(), Some("只读" | "复制原文")))
        );
    };
    let doc = "# 说明\n\n```rust\nfn demo() {}\n```";
    press(&mut rt, "file-project-p-README.md");
    rt.update(|s, _| projects::provide_text(s, doc));
    settle(&mut rt);
    check_layout(&rt, "file-document");
    press(&mut rt, "file-raw");
    check_layout(&rt, "file-source");
    press(&mut rt, "file-refresh");
    rt.update(|s, _| projects::provide_text(s, doc));
    settle(&mut rt);
    check_layout(&rt, "file-source");
    press(&mut rt, "file-rendered");
    check_layout(&rt, "file-document");
    // The directory is live while reading. The session and editor stay intact.
    press(&mut rt, "file-project-p-a.rs");
    rt.update(|s, _| projects::provide_text(s, &"fn main() {}\n".repeat(120)));
    settle(&mut rt);
    check_layout(&rt, "file-source");
    assert!(rect(&rt, "file-modes").is_none());
    press(&mut rt, "file-close");
    assert!(rt.state.in_chat() && rect(&rt, "compose").is_some());
    assert_eq!(rt.state.draft.text, "草稿不变");
    press(&mut rt, "file-project-p-README.md");
    rt.key(rune::KeyEvent {
        key: rune::Key::Escape,
        mods: Default::default(),
    });
    settle(&mut rt);
    assert!(rt.state.in_chat());
    press(&mut rt, "file-project-p-a.rs");
    rt.update(|s, _| s.receive(sample(false)));
    settle(&mut rt);
    assert!(rt.state.in_chat() && rt.state.projects.file.is_none());
    assert_eq!(rt.state.selected, "a");
    assert_eq!(rt.state.draft.text, "草稿不变");
    assert!(rx.try_recv().is_err());
}

#[test]
fn file_navigation_preserves_unsaved_settings_and_keeps_controls_visible() {
    let name = format!("{}.md", "较长的文件名".repeat(14));
    let leaf = format!("file-project-p-{name}");
    for (width, scale) in [(664., 1.), (740., 1.25), (1080., 2.)] {
        let (mut s, rx) = fixture();
        let mut event = sample(true);
        if let Event::Chat(page, _, _) = &mut event {
            let group = &mut page.groups[1];
            group.outline = None;
            group.projects.push(Project {
                id: "p".into(),
                name: "较长的项目名称".repeat(8),
                path: "/work".into(),
                icon: "book".into(),
                icon_version: 0,
            });
        }
        s.receive(event);
        s.draft = TextEdit::new("我的草稿");
        let mut rt = Runtime::new(s, view, (width, 535.), Env::new(true, scale));
        settle(&mut rt);
        press(&mut rt, "project-p-");
        complete(&mut rt, page("/work", &[(&name, Kind::File)]));
        rt.update(|s, _| {
            s.enter_settings();
            s.name = TextEdit::new("未保存");
        });
        settle(&mut rt);
        press(&mut rt, &leaf);
        assert!(rt.state.dirty() && rt.state.projects.file.is_none());
        press(&mut rt, "stay");
        assert!(rt.state.settings && rt.state.dirty());
        press(&mut rt, &leaf);
        press(&mut rt, "discard");
        assert!(!rt.state.settings && rect(&rt, "file-error").is_some());
        assert!(rt.elements().iter().any(|e| {
            e.text
                .as_deref()
                .is_some_and(|text| text.contains("0.36.0"))
        }));
        rt.update(|s, _| projects::provide_text(s, "# 说明"));
        settle(&mut rt);
        let mut x = rect(&rt, "main-panel").unwrap()[0];
        for key in [
            "file-name",
            "file-rendered",
            "file-raw",
            "file-refresh",
            "file-close",
        ] {
            let [left, y, w, h] = rect(&rt, key).unwrap();
            assert!(
                left >= x - 1.
                    && w > 0.
                    && left + w <= width
                    && y >= TITLEBAR_HEIGHT - 1.
                    && y + h <= TITLEBAR_HEIGHT + CHAT_HEADER + 1.,
                "{key}: {left}, {w}, {width}, {x}"
            );
            x = left + w;
        }
        assert_eq!(rect(&rt, "file-location").is_some(), width > 664.);
        press(&mut rt, "host-more-b");
        press(&mut rt, "host-status");
        assert!(rt.state.host.is_some() && rt.state.projects.file.is_none());
        press(&mut rt, &leaf);
        assert!(rt.state.host.is_none() && rt.state.projects.file.is_some());
        press(&mut rt, "item-b");
        assert!(rt.state.in_chat());
        assert_eq!(rt.state.drafts["a"].edit.text, "我的草稿");
        assert!(matches!(rx.try_recv(), Ok(Action::Open(id)) if id=="b"));
    }
}

fn wait_for_copy(rt: &mut Runtime<Desktop>) {
    for _ in 0..200 {
        let mut changed = false;
        rt.update(|s, tx| changed = projects::poll(s, tx));
        if changed {
            settle(rt);
            return;
        }
        std::thread::sleep(std::time::Duration::from_millis(10));
    }
    panic!("local copy timed out");
}

#[test]
fn local_documents_dispatch_copies_and_preview_actions_never_run_code() {
    use std::fs;
    let tmp = std::env::temp_dir().join(uuid::Uuid::new_v4().to_string());
    let root = tmp.join("办公");
    fs::create_dir_all(&root).unwrap();
    let doc = "演示 文件.PPTX";
    let script = "test.js";
    let image = "原图.png";
    fs::write(root.join(doc), b"presentation").unwrap();
    fs::write(root.join(script), b"// text").unwrap();
    fs::write(
        root.join(image),
        include_bytes!("../../../../assets/tray-dark-32.png"),
    )
    .unwrap();
    let (mut s, rx) = fixture();
    s.cfg.workspace = tmp.join("workspace");
    let mut event = update(Some("a"), true);
    if let Event::Chat(page, _, _) = &mut event {
        let g = &mut page.groups[0];
        assert!(g.local);
        g.project_read = true;
        g.project_binding = Some("connection-A".into());
        g.projects.push(Project {
            id: "p".into(),
            name: "办公".into(),
            icon: "book".into(),
            icon_version: 0,
            path: root.to_str().unwrap().into(),
        });
    }
    s.receive(event);
    s.draft = TextEdit::new("保留草稿");
    let mut rt = Runtime::new(s, view, (740., 580.), Env::new(true, 1.25));
    settle(&mut rt);
    press(&mut rt, "project-p-");
    complete(
        &mut rt,
        page(
            "",
            &[
                (doc, Kind::File),
                (script, Kind::File),
                (image, Kind::File),
                ("link.pdf", Kind::Link),
            ],
        ),
    );
    assert!(rect(&rt, "file-project-p-link.pdf").is_none());
    press(&mut rt, &format!("file-project-p-{doc}"));
    assert!(rt.state.in_chat());
    wait_for_copy(&mut rt);
    let mut requests = rt.take_path_requests();
    assert_eq!(requests.len(), 1);
    let copy = requests.remove(0).path;
    assert_eq!(copy.file_name().unwrap(), doc);
    assert!(copy.starts_with(tmp.join("project-copies")));
    assert_eq!(fs::read(&copy).unwrap(), b"presentation");
    assert!(fs::metadata(&copy).unwrap().permissions().readonly());
    assert!(rect(&rt, "project-save-copy").is_some());
    press(&mut rt, "project-reveal");
    assert_eq!(rt.take_path_requests()[0].path, copy);
    press(&mut rt, "project-save-copy");
    let saved = tmp.join("演示 另存.pptx");
    rt.resolve_file_dialog(Some(saved.clone())).unwrap();
    settle(&mut rt);
    wait_for_copy(&mut rt);
    assert_eq!(fs::read(&saved).unwrap(), b"presentation");
    assert!(rt.take_path_requests().is_empty());
    press(&mut rt, "project-copy-close");
    assert!(rect(&rt, "project-copy-status").is_none());

    press(&mut rt, &format!("file-project-p-{image}"));
    wait_for_copy(&mut rt);
    let picture = rt.take_path_requests().remove(0).path;
    assert_eq!(
        fs::read(&picture).unwrap(),
        fs::read(root.join(image)).unwrap()
    );
    assert!(rt.state.in_chat());
    press(&mut rt, &format!("preview-project-p-{image}"));
    assert!(rt.take_path_requests().is_empty());
    rt.update(|s, _| s.sidebar_collapsed = true);
    settle(&mut rt);
    press(&mut rt, "file-open-local");
    wait_for_copy(&mut rt);
    assert!(rect(&rt, "project-reveal").is_some());
    rt.update(|s, _| s.sidebar_collapsed = false);
    settle(&mut rt);
    let original = rt.take_path_requests().remove(0).path;
    assert_ne!(original, root.join(image));
    assert_eq!(
        fs::read(&original).unwrap(),
        fs::read(root.join(image)).unwrap()
    );
    press(&mut rt, &format!("file-project-p-{script}"));
    wait_for_copy(&mut rt);
    let script_copy = rt.take_open_with_requests().remove(0);
    assert!(script_copy.application.ends_with("notepad.exe"));
    assert!(rt.take_path_requests().is_empty());
    press(&mut rt, &format!("preview-project-p-{script}"));
    rt.update(|s, _| projects::provide_text(s, "// text"));
    settle(&mut rt);
    assert!(rect(&rt, "file-source").is_some());
    assert!(rt.take_open_with_requests().is_empty());
    press(&mut rt, "file-open-local");
    wait_for_copy(&mut rt);
    assert!(rt.take_path_requests().is_empty());
    let mut editors = rt.take_open_with_requests();
    assert_eq!(editors.len(), 1);
    let editor = editors.remove(0);
    assert!(editor.application.is_absolute() && editor.application.ends_with("notepad.exe"));
    assert_eq!(fs::read(&editor.paths[0]).unwrap(), b"// text");
    press(&mut rt, "file-close");
    assert_eq!(rt.state.draft.text, "保留草稿");
    assert!(rx.try_recv().is_err());
    for path in [
        copy,
        picture,
        original,
        script_copy.paths[0].clone(),
        editor.paths[0].clone(),
    ] {
        let mut permissions = fs::metadata(&path).unwrap().permissions();
        permissions.set_readonly(false);
        fs::set_permissions(path, permissions).unwrap();
    }
    fs::remove_dir_all(tmp).unwrap();
}

#[test]
fn remote_drive_names_never_dispatch_to_local_applications() {
    let (mut s, _rx) = fixture();
    let mut event = sample(true);
    if let Event::Chat(page, _, _) = &mut event {
        let g = &mut page.groups[1];
        g.outline = None;
        g.projects.push(Project {
            id: "p".into(),
            name: "远程".into(),
            icon: "book".into(),
            icon_version: 0,
            path: r"C:\work".into(),
        });
    }
    s.receive(event);
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    settle(&mut rt);
    press(&mut rt, "project-p-");
    complete(
        &mut rt,
        page("", &[("remote.pdf", Kind::File), ("remote.js", Kind::File)]),
    );
    for name in ["remote.pdf", "remote.js"] {
        press(&mut rt, &format!("file-project-p-{name}"));
        assert!(rt.state.projects.file.is_some());
        assert!(rect(&rt, "file-open-local").is_none());
        assert!(rt.file_dialog().is_none() && rect(&rt, "file-download").is_none());
        assert!(rect(&rt, "project-copy-status").is_none());
        assert!(rt.take_path_requests().is_empty() && rt.take_open_with_requests().is_empty());
    }
}

#[test]
fn remote_click_downloads_original_and_separate_preview_keeps_drafts() {
    use crate::account::{Command, download::Block};
    use std::{fs, sync::mpsc, time::Duration};
    let tmp = std::env::temp_dir().join(uuid::Uuid::new_v4().to_string());
    fs::create_dir_all(&tmp).unwrap();
    let dest = tmp.join("另存.xlsx");
    let (mut s, rx) = fixture();
    let (sender, commands) = mpsc::channel();
    s.login.sender = Some(sender);
    let mut event = sample(true);
    if let Event::Chat(page, _, _) = &mut event {
        let g = &mut page.groups[1];
        assert!(!g.local);
        g.outline = None;
        g.project_download = true;
        g.project_read = true;
        g.projects.push(Project {
            id: "p".into(),
            name: "异地".into(),
            icon: "book".into(),
            icon_version: 0,
            path: r"C:\office".into(),
        });
    }
    s.receive(event);
    s.draft = TextEdit::new("保留草稿");
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.25));
    settle(&mut rt);
    press(&mut rt, "project-p-");
    complete(
        &mut rt,
        page(
            "",
            &[
                ("预算.xlsx", Kind::File),
                ("notes.md", Kind::File),
                ("link", Kind::Link),
                ("images.png", Kind::File),
            ],
        ),
    );
    assert!(rect(&rt, "file-project-p-link").is_none());
    assert!(rect(&rt, "preview-project-p-预算.xlsx").is_none());
    for name in ["预算.xlsx", "notes.md", "images.png"] {
        press(&mut rt, &format!("file-project-p-{name}"));
        let dialog = &rt.file_dialog().unwrap().1;
        assert_eq!(dialog.file_name.as_deref(), Some(name));
        assert!(!dialog.add_to_recent && dialog.directory.is_none());
        rt.resolve_file_dialog(None).unwrap();
        settle(&mut rt);
        assert!(rt.state.in_chat() && commands.try_recv().is_err());
    }
    press(&mut rt, "preview-project-p-notes.md");
    rt.update(|s, _| projects::provide_text(s, "# 只读"));
    settle(&mut rt);
    assert!(rect(&rt, "file-document").is_some());
    assert!(rect(&rt, "file-open-local").is_none());
    press(&mut rt, "file-download");
    rt.resolve_file_dialog(None).unwrap();
    settle(&mut rt);
    press(&mut rt, "file-close");
    let start = |rt: &mut Runtime<Desktop>| {
        press(rt, "file-project-p-预算.xlsx");
        rt.resolve_file_dialog(Some(dest.clone())).unwrap();
        settle(rt);
        let Command::Download(_, q, reply) = commands.recv_timeout(Duration::from_secs(2)).unwrap()
        else {
            panic!("expected download")
        };
        assert_eq!(q.offset, 0);
        assert_eq!(q.parts, vec!["预算.xlsx"]);
        assert_eq!(q.binding, "server-B");
        assert!(!dest.exists());
        reply
    };
    let block = |n| {
        Ok(Block {
            size: 4,
            bytes: vec![0, n],
            version: format!("{n:064x}"),
        })
    };
    let wait = |rt: &mut Runtime<Desktop>, key| {
        for _ in 0..120 {
            rt.update(|s, tx| {
                projects::poll(s, tx);
            });
            if rect(rt, key).is_some() {
                return;
            }
            settle(rt);
            std::thread::sleep(Duration::from_millis(5));
        }
        panic!("missing {key}");
    };
    let cancel = start(&mut rt);
    press(&mut rt, "download-close");
    cancel.send(block(1)).unwrap();
    assert!(!dest.exists());
    start(&mut rt).send(block(1)).unwrap();
    let Command::Download(_, q, reply) = commands.recv_timeout(Duration::from_secs(2)).unwrap()
    else {
        panic!()
    };
    assert_eq!(q.offset, 1);
    reply.send(block(2)).unwrap();
    wait(&mut rt, "download-retry");
    assert!(!dest.exists());
    start(&mut rt)
        .send(Ok(Block {
            size: 3,
            version: "1".repeat(64),
            bytes: vec![0, 254, 255],
        }))
        .unwrap();
    wait(&mut rt, "download-reveal");
    assert_eq!(fs::read(&dest).unwrap(), [0, 254, 255]);
    assert!(rt.take_path_requests().is_empty() && rt.take_open_with_requests().is_empty());
    press(&mut rt, "download-reveal");
    assert_eq!(rt.take_path_requests().remove(0).path, dest);
    assert_eq!(rt.state.draft.text, "保留草稿");
    assert!(rx.try_recv().is_err());
    fs::remove_file(&dest).unwrap();
    let pending = start(&mut rt);
    rt.update(|s, _| s.groups[1].project_binding = Some("changed".into()));
    pending
        .send(Ok(Block {
            size: 0,
            version: "1".repeat(64),
            bytes: vec![],
        }))
        .unwrap();
    rt.update(|s, tx| {
        projects::poll(s, tx);
    });
    for _ in 0..100 {
        if fs::read_dir(&tmp).unwrap().next().is_none() {
            break;
        }
        std::thread::sleep(Duration::from_millis(10));
    }
    assert!(!dest.exists());
    fs::remove_dir(&tmp).unwrap();
}
