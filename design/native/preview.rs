// Included in desktop::tests only when the ui-preview feature is enabled.
// Use the real application view with isolated local fixtures and no worker.
#[test]
#[ignore = "render the desktop archive directory and footer without a worker"]
fn archive_reference() {
    std::fs::create_dir_all("../../out/design-proof").unwrap();
    render_reference("archive-footer", (740., 535.), "1", false, false);
    render_reference("archive-busy", (740., 535.), "1.25", false, false);
    render_reference("archive-hover", (740., 535.), "1.25", false, false);
    render_reference("archive-menu", (740., 535.), "1.25", false, false);
    render_reference("archive-main", (740., 535.), "1.25", false, false);
    render_reference("archive-main-pinned", (664., 535.), "1.5", false, false);
    render_reference("archive-pinned", (740., 535.), "1.25", false, false);
    render_reference("archive-unpin", (664., 535.), "1.5", false, false);
    render_reference("archive-history", (740., 535.), "1.5", false, false);
    render_reference("archive-offline", (664., 535.), "1", false, false);
}

#[test]
#[ignore = "run design/native/render.ps1 for the reference screenshot"]
fn compact_reference() {
    for target in [
        "tip-new",
        "tip-settings",
        "tip-menu-session",
        "options-hover-fast",
        "options-hover-save",
        "options-hover-cancel",
        "draft-select",
        "tip-attach",
        "tip-context",
        "tip-voice",
        "tip-caption",
        "tip-model",
        "tip-send",
        "options-long",
        "options-models",
        "options-efforts",
        "empty",
        "fast",
    ] {
        render_reference(target, (740., 535.), "1", false, false);
    }
    for target in [
        "activity-bar",
        "activity-open",
        "activity-done",
        "activity-remote",
        "activity-failed",
        "activity-group",
    ] {
        let size = if matches!(
            target,
            "activity-failed" | "activity-remote" | "activity-group"
        ) {
            (740., 535.)
        } else {
            (940., 680.)
        };
        render_reference(target, size, "1", false, false);
    }
    render_reference("context-confirm", (740., 535.), "1.25", false, false);
    render_reference("context-start", (740., 535.), "1.25", false, false);
    render_reference("menu-session", (940., 680.), "1", false, false);
    render_reference("menu-view-collapsed", (740., 535.), "1.25", true, false);
    render_reference("menu-help", (740., 535.), "1.5", false, false);
    render_reference("brand-175", (740., 535.), "1.75", false, false);
    render_reference("brand-200", (740., 535.), "2", false, false);
    render_reference("options", (940., 680.), "1", false, false);
    render_reference("options-narrow", (740., 535.), "1", false, false);
    render_reference("proposed", (940., 680.), "1", false, false);
    render_reference("collapsed", (940., 680.), "1", true, false);
    render_reference("settings", (940., 680.), "1.25", false, true);
    render_reference("settings-narrow", (740., 535.), "1", false, true);
    render_reference("leave", (740., 535.), "1", false, true);
    render_reference("restore", (740., 535.), "1", false, true);
    render_reference("narrow", (740., 535.), "1.5", false, false);
    render_reference("narrow-collapsed", (740., 535.), "1.5", true, false);
}

#[test]
#[ignore = "render isolated session controls with the ui-preview feature"]
fn session_reference() {
    render_reference("session-queue", (940., 680.), "1", false, false);
    render_reference("session-paused", (740., 535.), "1.25", false, false);
}

#[test]
#[ignore = "render the one-line Windows session header without starting an agent"]
fn header_reference() {
    std::fs::create_dir_all("../../out/design-proof").unwrap();
    render_reference("header-normal", (854., 560.), "1.5", false, false);
    render_reference("header-pausing", (854., 560.), "1.5", false, false);
    render_reference("header-paused", (854., 560.), "1.5", false, false);
    render_reference("header-hover", (854., 560.), "1.5", false, false);
    render_reference("header-narrow", (740., 535.), "1", false, false);
    render_reference("header-queue", (740., 535.), "1.25", true, false);
    render_reference("header-offline", (740., 535.), "1.75", false, false);
    render_reference("header-model", (940., 610.), "1", false, false);
    render_reference("header-usage", (740., 535.), "2", false, false);
}

#[test]
#[ignore = "render context usage controls at Windows display scales"]
fn context_meter_reference() {
    fn meters(samples: &[Desktop; 9], cx: &mut Cx<[Desktop; 9]>) -> El {
        let scale = cx.env().scale;
        let mut stack = col().w_full().h_full().padding(8.).gap(4.).fill(c(WHITE));
        for (i, s) in samples.iter().enumerate() {
            stack = stack.child(rune::memo(format!("sample-{i}"), i, || {
                row().child(context_ui::usage_trigger(s, false, scale))
            }));
        }
        stack
    }
    let folder = std::path::PathBuf::from("../../out/design-proof");
    std::fs::create_dir_all(&folder).unwrap();
    for scale in ["1", "1.25", "1.5", "1.75", "2"] {
        let samples = [
            None,
            Some(0),
            Some(95),
            Some(250),
            Some(500),
            Some(732),
            Some(899),
            Some(900),
            Some(1000),
        ]
        .map(|used| {
            let (mut s, _) = fixture();
            s.receive(update(Some("a"), true));
            s.usage = used.and_then(|n| crate::wire::Usage::new(n, 1000));
            s
        });
        let spec = AppSpec {
            families: (FONT_UI, FONT_MONO),
            ..AppSpec::without_init("Context meter", (168., 300.), meters)
        };
        let path = folder.join(format!("context-meter-{scale}.png"));
        let args = [
            "--snap",
            path.to_str().unwrap(),
            "--at",
            "0.95",
            "--scale",
            scale,
        ];
        rune::try_run_windows_with_args_report(
            rune::RunOptions::default(),
            args.into_iter().map(String::from),
            move |_| {
                vec![rune::WindowSpec::from_app(
                    "meter",
                    spec.with_state(samples),
                )]
            },
        )
        .unwrap()
        .expect("Rune context meter preview");
    }
}

#[test]
#[ignore = "render the two single-host panels with synthetic samples"]
fn host_reference() {
    render_reference("host-linux", (740., 535.), "1", false, false);
    render_reference("host-windows", (940., 680.), "1.25", false, false);
    render_reference("host-hover-name", (940., 535.), "1.5", false, false);
    render_reference("host-hover-add", (940., 535.), "1.5", false, false);
}

#[test]
#[ignore = "render current-call cancellation with synthetic messages"]
fn cancel_reference() {
    for name in ["cancel-running", "cancel-paused", "cancel-done"] {
        render_reference(name, (940., 680.), "1.25", false, false);
    }
}

fn render_reference(name: &str, size: (f32, f32), scale: &str, collapsed: bool, settings: bool) {
    let (mut s, _rx) = fixture();
    s.cfg.name = "办公室".into();
    s.name = TextEdit::new(&s.cfg.name);
    s.receive(update(Some("b"), true));
    for (i, group) in s.groups.iter_mut().enumerate() {
        group.agent = if i == 0 { "办公室" } else { "笔记本" }.into();
        group.sessions[0].pending = i == 0;
        group.sessions[0].main = false;
        group.sessions[0].archive_binding = format!("row-{i}");
        group.sessions[0].pin_binding = format!("row-{i}/p0");
        group.sessions.insert(
            0,
            Session {
                key: None,
                icon: "chat".into(),
                appearance_version: Some(0),
                archive_binding: format!("main-{i}"),
                pin_binding: format!("main-{i}/p0"),
                pin_order: 0,
                archived_at: None,
                id: format!("m{i}"),
                name: "会话 01".into(),
                main: true,
                pending: false,
                paused: false,
                busy: false,
                waiting: 0,
            },
        );
    }
    s.select("b");
    // The release guide compares two views of the same conversation. Keep
    // the eight-turn density baseline for the regular reference images.
    if size.0 == 740. {
        s.turns = [
            (
                "这个会话用的是哪台电脑？",
                "当前是笔记本的「开发」会话。办公室的任务也在继续。",
            ),
            (
                "能把左侧的列表藏起来吗？",
                "点窗口左上角的侧边栏按钮，聊天区就会变宽。",
            ),
            (
                "怎么再把列表打开？",
                "再点一次原来的位置。正在编辑的消息还会留在输入框里。",
            ),
        ]
        .into_iter()
        .enumerate()
        .map(|(i, (question, answer))| Turn {
            request: None,
            parts: vec![],
            reply_files: vec![],
            phase: String::new(),
            at: MessageTime::from_seconds(1798105124 + i as i64 * 120),
            answered_at: MessageTime::from_seconds(1798105200 + i as i64 * 120),
            context_after: false,
            id: String::new(),
            question: question.into(),
            answer: answer.into(),
            state: "completed".into(),
        })
        .collect();
        s.draft = TextEdit::new("继续查看笔记本上的任务");
    } else {
        s.turns = (1..=8)
            .map(|i| Turn {
                request: None,
                parts: vec![],
                reply_files: vec![],
                phase: String::new(),
                at: MessageTime::from_seconds(1798105124 + i * 120),
                answered_at: MessageTime::from_seconds(1798105200 + i * 120),
                context_after: false,
                id: format!("demo-{i}"),
                question: format!("第 {i} 次检查能否通过？"),
                answer: format!("已完成第 {i} 次检查，所有项目均通过，可以继续下一步。"),
                state: "completed".into(),
            })
            .collect();
        s.draft = TextEdit::new("继续查看这个会话");
    }
    if matches!(name, "session-queue" | "session-paused") {
        let paused = name == "session-paused";
        let now = std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .unwrap()
            .as_secs();
        let session = s
            .groups
            .iter_mut()
            .flat_map(|g| &mut g.sessions)
            .find(|entry| entry.id == "b")
            .unwrap();
        session.busy = true;
        session.paused = paused;
        session.pending = true;
        session.waiting = 1;
        s.turns.clear();
        s.pending = true;
        for (i, (question, state)) in [
            (
                "检查今天的部署记录",
                if paused { "suspended" } else { "running" },
            ),
            ("按服务汇总异常", "queued"),
        ]
        .into_iter()
        .enumerate()
        {
            s.turns.push(Turn {
                request: None,
                parts: vec![],
                reply_files: vec![],
                phase: String::new(),
                at: MessageTime::from_seconds(now as i64 - 95 + 60 * i as i64),
                answered_at: MessageTime::default(),
                context_after: false,
                id: format!("example-{i}"),
                question: question.into(),
                answer: String::new(),
                state: state.into(),
            });
        }
        let item = |i: usize| {
            serde_json::json!({
                "id":s.turns[i].id, "summary":s.turns[i].question, "state":s.turns[i].state,
                "source":if i==0 {"网页对话"} else {"桌面对话"}, "async":false, "selector":"replyTo:",
                "at":now-95+60*i as u64,
            })
        };
        s.control = Some(
            serde_json::from_value(serde_json::json!({
                "version":"preview", "online":true, "paused":paused, "busy":true, "supported":true,
                "currentCall":item(0), "waitingCalls":[item(1)]
            }))
            .unwrap(),
        );
        s.bind_transcript(None);
        s.show_transcript(true);
        s.draft = TextEdit::new("整理成一份简报");
    }
    if name.starts_with("activity-") {
        activity_tests::example(&mut s, name);
    }
    if name.starts_with("cancel-") {
        cancel_tests::example(&mut s, name);
    }
    s.sidebar_collapsed = collapsed;
    s.settings = settings;
    if name.starts_with("mcp-") {
        mcp_ui::preview(&mut s, name=="mcp-edit");
    }
    if name.starts_with("archive-") {
        let mut old = s.groups[1].sessions[1].clone();
        old.id = "previous".into();
        old.name = "上周简报".into();
        old.archive_binding = "previous/1".into();
        old.archived_at = Some(1);
        s.groups[1].archived_sessions.push(old);
        if name == "archive-history" {
            let mut t = s.groups[1].sessions.remove(1);
            t.archived_at = Some(2);
            s.groups[1].archived_sessions.push(t);
            s.select("b");
            s.archive.showing = true;
        } else if name == "archive-offline" {
            s.state = State::Offline;
            s.detail = "本机连接断开".into();
        } else if name == "archive-menu" {
            s.archive.menu =
                archive_ui::RowMenu::for_session(&s.groups[1], &s.groups[1].sessions[1]);
        } else if matches!(name, "archive-main" | "archive-main-pinned") {
            s.groups[0].sessions[1].pin_order = 1;
            let main = &mut s.groups[0].sessions[0];
            main.busy = true;
            if name == "archive-main-pinned" {
                main.pin_order = 2;
            }
            s.archive.menu =
                archive_ui::RowMenu::for_session(&s.groups[0], &s.groups[0].sessions[0]);
        } else if matches!(name, "archive-pinned" | "archive-unpin") {
            s.groups[0].sessions[1].pin_order = 1;
            s.groups[0].sessions[0].busy = true;
            s.groups[1].sessions[1].pin_order = 1;
            if name == "archive-unpin" {
                s.groups[0].sessions[1].name = "一个非常长的会话名称".into();
                s.archive.menu =
                    archive_ui::RowMenu::for_session(&s.groups[0], &s.groups[0].sessions[1]);
            }
        } else if matches!(name, "archive-busy" | "archive-hover") {
            s.groups[0].sessions[0].busy = true;
        }
    }
    if name.starts_with("header-") {
        let queue = name == "header-queue";
        let paused = queue || name == "header-paused";
        let offline = name == "header-offline";
        s.turns.truncate(2);
        s.turns[0].question = "可以一次粘贴多个文件吗？".into();
        s.turns[0].answer = "可以。选中文件并复制，在输入框按 Ctrl+V 即可。".into();
        s.turns[1].question = "粘贴后就会上传吗？".into();
        s.turns[1].answer = "发送时才会上传。发送前可以继续编辑或删除附件。".into();
        s.draft = TextEdit::new("");
        let group = &mut s.groups[1];
        group.agent = "DESKTOP-EXAMPLE-0a3ce3cf".into();
        group.ready = !offline;
        let session = group
            .sessions
            .iter_mut()
            .find(|entry| entry.id == "b")
            .unwrap();
        session.name = if queue || offline {
            "应用界面与使用体验优化"
        } else {
            "main"
        }
        .into();
        session.icon = "robot".into();
        session.waiting = usize::from(queue);
        session.paused = paused;
        s.select("b");
        s.control = context_tests::status_fixture("", paused, queue).control;
        s.pausing = name == "header-pausing";
        s.control.as_mut().unwrap().online = !offline;
        s.usage = crate::wire::Usage::new(if offline { 1000 } else { 380 }, 1000);
        s.profile.as_mut().unwrap().current.effort = "max".into();
        if name == "header-model" {
            execution_ui::open(&mut s);
        }
        s.usage_open = name == "header-usage";
    }
    if name == "context-confirm" {
        context_ui::open(&mut s);
    } else if name == "context-start" {
        s.turns.last_mut().unwrap().context_after = true;
        s.can_start_context = false;
    }
    s.menu = match name {
        "menu-session" => Some(caption::Menu::Session),
        "menu-view-collapsed" => Some(caption::Menu::View),
        "menu-help" => Some(caption::Menu::Help),
        _ => None,
    };
    if name == "settings-narrow" || name == "leave" {
        s.name = TextEdit::new("办公室-01");
        if name == "leave" {
            s.departure = Some(Destination::Chat);
        }
    }
    if name == "restore" {
        s.guide.preview_default_for_test(&s.cfg.workspace);
    }
    if name == "empty" {
        s.turns.clear();
        s.draft = TextEdit::new("");
    }
    if name == "draft-select" {
        s.draft.set_selection(0, "继续查看".len());
    }
    if name == "options-long" {
        s.draft = TextEdit::new(&"这是一份还没有发送的长草稿。".repeat(24));
    }
    if name == "fast" || name == "options" {
        s.profile.as_mut().unwrap().current.fast = true;
    }
    if name.starts_with("options") {
        execution_ui::open(&mut s);
        let e = s.editor.as_mut().unwrap();
        if name == "options-models" {
            e.page = execution_ui::Page::Models;
        }
        if name == "options-efforts" {
            e.page = execution_ui::Page::Efforts;
        }
    }
    if name == "host-linux" || name == "host-windows" {
        let os = if name == "host-linux" {
            rewire_core::host::System::Linux
        } else {
            rewire_core::host::System::Windows
        };
        s.groups[1].agent = "工作站".into();
        host_tests::example(&mut s, os);
    }
    if matches!(name, "host-groups" | "host-group-menu") {
        for (n, g) in s.groups.iter_mut().enumerate() {
            let key = g.sessions[1].id.clone();
            let f = format!("folder{}", n);
            let sub = format!("nested{}", n);
            g.outline=Some(serde_json::from_value(serde_json::json!({
                "binding":"v1", "folders":[{"id":f,"parent":"","name":if n==0{"工作"}else{"项目文件"}},
                    {"id":sub,"parent":f,"name":if n==0{"研发进度"}else{"资料整理"}}],
                "members":{(key):sub}
            })).unwrap());
        }
        if name == "host-group-menu" {
            s.folders.popup = Some(folders::Target::new(&s.groups[1], "folder1"))
        }
    }
    if name.starts_with("host-project") {
        projects::preview(&mut s, name);
        let id = match name {
            "host-project-host-menu" => Some(""),
            "host-project-actions" => Some("sample"),
            _ => None,
        };
        if let Some(id) = id {
            s.folders.popup = Some(folders::Target::new(&s.groups[1], id));
        }
    }
    let spec = AppSpec::<Desktop> {
        scenes: &[
            ("archive-hover", |_| rune::scene_hover("item-a")),
            ("header-hover", |_| rune::scene_hover("session-toggle")),
            ("host-hover-name", |_| rune::scene_hover("host-fold-m0")),
            ("host-hover-add", |_| rune::scene_hover("host-more-m1")),
            ("tip-attach", |_| rune::scene_hover("attach")),
            ("tip-context", |_| rune::scene_hover("composer-context")),
            ("tip-voice", |_| rune::scene_hover("voice")),
            ("tip-caption", |_| rune::scene_hover("toggle-sidebar")),
            ("tip-model", |_| rune::scene_hover("session-options")),
            ("tip-send", |_| rune::scene_hover("send")),
            ("tip-new", |_| rune::scene_hover("host-more-m0")),
            ("tip-settings", |_| rune::scene_hover("settings")),
            ("tip-menu-session", |_| rune::scene_hover("menu-session")),
            ("options-hover-fast", |_| rune::scene_hover("fast")),
            ("options-hover-save", |_| rune::scene_hover("save-options")),
            ("options-hover-cancel", |_| {
                rune::scene_hover("cancel-options")
            }),
            ("draft-select", |_| rune::scene_focus("draft-b", true)),
        ],
        families: (FONT_UI, FONT_MONO),
        ..AppSpec::without_init("Rewire Agent", size, view)
    };
    let image = format!("../../out/design-proof/{name}.png");
    let tree = if name == "proposed" { "proof" } else { name };
    let tree = format!("../../out/design-proof/{tree}.json");
    let mut args = vec![
        "--snap",
        image.as_str(),
        "--at",
        "0.95",
        "--scale",
        scale,
        "--tree",
        tree.as_str(),
    ];
    if name.starts_with("tip-")
        || name.starts_with("host-hover-")
        || name.starts_with("options-hover-")
        || matches!(name, "draft-select" | "header-hover" | "archive-hover")
    {
        args.extend(["--scene", name]);
    }
    rune::try_run_windows_with_args_report(
        rune::RunOptions::default(),
        args.into_iter().map(String::from),
        move |_| {
            vec![rune::WindowSpec::from_app(
                "preview",
                spec.with_state(s)
                    .titlebar(rune::Titlebar::new(TITLEBAR_HEIGHT))
                    .color_scheme(rune::ColorScheme::Light),
            )]
        },
    )
    .unwrap()
    .expect("Rune preview");
}

#[test]
#[ignore = "render the nested sidebar and its group menu with local fixtures"]
fn groups_reference() {
    std::fs::create_dir_all("../../out/design-proof").unwrap();
    render_reference("host-groups", (940., 680.), "1", false, false);
    render_reference("host-group-menu", (740., 535.), "1.25", false, false);
}

#[test]
#[ignore = "render the project directory picker and file tree with local fixtures"]
fn projects_reference() {
    std::fs::create_dir_all("../../out/design-proof").unwrap();
    render_reference("host-projects", (940., 680.), "1", false, false);
    render_reference("host-project-host-menu", (940., 680.), "1.25", false, false);
    render_reference("host-project-actions", (940., 680.), "1.25", false, false);
    render_reference("host-project-picker", (740., 535.), "1.25", false, false);
    render_reference("host-project-icons", (740., 535.), "1.25", false, false);
}

#[test]
#[ignore = "render project files in the main pane without starting an agent"]
fn project_file_reference() {
    std::fs::create_dir_all("../../out/design-proof").unwrap();
    render_reference("host-project-code", (1080., 680.), "1.25", false, false);
    render_reference("host-project-markdown", (740., 535.), "1.5", false, false);
}

#[test]
#[ignore = "render local MCP settings with synthetic entries"]
fn mcp_reference() {
    std::fs::create_dir_all("../../out/design-proof").unwrap();
    render_reference("mcp-settings", (940., 680.), "1", false, true);
    render_reference("mcp-edit", (740., 535.), "1.25", false, true);
}
