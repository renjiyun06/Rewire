use super::caption_tests::{key, press, settle};
use rune::{Env, Key, Runtime};

#[test]
fn confirmation_preserves_remote_draft_and_replaces_only_the_context() {
    let (mut s, rx) = fixture();
    s.receive(update(Some("b"), true));
    s.draft = TextEdit::new("保留我的草稿");
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    settle(&mut rt);
    for cancel in 0..3 {
        if cancel == 0 {
            press(&mut rt, "menu-session");
            press(&mut rt, "menu-context");
        } else {
            press(&mut rt, "context-usage");
            press(&mut rt, "start-context");
        }
        assert!(rt.state.context.is_some() && rt.state.menu.is_none() && !rt.state.can_send());
        match cancel {
            0 => key(&mut rt, Key::Escape),
            1 => press(&mut rt, "context-cancel"),
            _ => press(&mut rt, "context-confirm"),
        }
        assert!(rt.state.context.is_none());
        if cancel < 2 {
            assert!(rx.try_recv().is_err() && rt.state.can_send());
        }
    }
    assert!(
        matches!(rx.try_recv(), Ok(Action::NewContext{id,binding,revision})
        if id=="b" && binding=="binding/b" && revision=="1")
    );
    assert!(rt.state.working && !rt.state.can_send());
    let mut event = update(Some("b"), true);
    if let Event::Chat(page, _, _) = &mut event {
        let v = page.view.as_mut().unwrap();
        v.binding.push_str("/new");
        v.revision = "2".into();
        v.turns.as_mut().unwrap()[0].context_after = true;
        v.can_start_context = false;
    }
    rt.state.receive(event);
    // Rebuild the snapshot as on a fresh view of the acknowledged page.
    let mut rt = Runtime::new(rt.state, view, (740., 535.), Env::new(true, 1.));
    settle(&mut rt);
    assert!(
        rt.elements()
            .iter()
            .any(|e| e.key.as_deref() == Some("context-after-0"))
    );
    assert!(!context_ui::available(&rt.state) && rt.state.can_send());
    assert_eq!(rt.state.draft.text, "保留我的草稿");
    assert_eq!(rt.state.selected, "b");
    assert!(rt.state.profile.is_some() && rx.try_recv().is_err());
}

#[test]
fn new_context_fails_closed_on_late_refresh_and_changed_targets() {
    for n in 0..7 {
        let (mut s, rx) = fixture();
        s.receive(update(Some("a"), true));
        context_ui::open(&mut s);
        assert!(s.context.is_some());
        match n {
            0 => s.pending = true,
            1 => s.can_start_context = false,
            2 => s.binding = Some("reconnected".into()),
            3 => s.select("b"),
            4 => s.stored = false,
            5 => s.receive(Event::SyncError("离线".into(), false)),
            _ => {
                let mut ev = update(Some("a"), false);
                if let Event::Chat(page, _, _) = &mut ev {
                    page.view.as_mut().unwrap().revision = "2".into();
                }
                s.receive(ev);
            }
        }
        context_ui::confirm(&mut s);
        assert!(s.context.is_none() && rx.try_recv().is_err());
    }
}

#[test]
fn context_detail_keeps_disabled_action_in_place() {
    for n in 0..6 {
        let (mut s, rx) = fixture();
        s.receive(update(Some("a"), true));
        match n {
            0 => s.pending = true,
            1 => s.working = true,
            2 => s.can_start_context = false,
            3 => s.turns.clear(),
            4 => s.turns.last_mut().unwrap().context_after = true,
            _ => s.stored = false,
        }
        let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
        settle(&mut rt);
        press(&mut rt, "context-usage");
        let items = rt.elements();
        let control = items
            .iter()
            .find(|e| e.key.as_deref() == Some("start-context"))
            .unwrap();
        assert!(control.disabled && !control.focusable);
        press(&mut rt, "start-context");
        assert!(rt.state.context.is_none() && rx.try_recv().is_err());
    }
}

pub(super) fn status_fixture(state: &str, paused: bool, waiting: bool) -> Desktop {
    let (mut s, _) = fixture();
    let mut ev = update(Some("b"), true);
    if let Event::Chat(page, _, _) = &mut ev {
        use serde_json::json;
        let v = page.view.as_mut().unwrap();
        let call = json!({"id":"c","summary":"检查","state":state,"source":"程序调用","async":true,"selector":"check","at":100});
        v.control = Some(
            serde_json::from_value(json!({
                "online":true,"paused":paused,"supported":true,"busy":!state.is_empty() || waiting,
                "version":"v1","currentCall": (!state.is_empty()).then(||call.clone()),
                "waitingCalls": if waiting {json!([call])} else {json!([])}
            }))
            .unwrap(),
        );
        v.usage = crate::wire::Usage::new(24499, 258400);
    }
    s.receive(ev);
    s
}
#[test]
fn context_dropdown_reports_counts_and_closes_without_sending() {
    use super::activity_tests::rect;
    let mut s = status_fixture("", false, false);
    s.draft = TextEdit::new("草稿");
    assert_eq!(context_ui::percent(s.usage), "9.5%");
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.5));
    settle(&mut rt);
    press(&mut rt, "context-usage");
    let btn = rect(&rt, "context-usage").unwrap();
    let panel = rect(&rt, "usage-details").unwrap();
    assert!(panel[1] >= btn[1] + btn[3] && panel[0] + panel[2] <= 740.);
    assert!(rect(&rt, "context-window").is_some() && rect(&rt, "context-used").is_some());
    assert!(!rt.state.can_send());
    key(&mut rt, Key::Escape);
    assert!(!rt.state.usage_open && rt.state.can_send());
    press(&mut rt, "context-usage");
    rt.state.receive(update(Some("a"), true));
    assert!(!rt.state.usage_open && rt.state.usage.is_none());
    assert_eq!(context_ui::percent(rt.state.usage), "—");
}

#[test]
fn pi_header_and_executor_switch_keep_labels_short() {
    use super::activity_tests::rect;
    use crate::execution::{Executor, Model};
    let mut s = status_fixture("", false, false);
    let profile = s.profile.as_mut().unwrap();
    let model = Model {
        executor: Executor::Pi,
        id: "openrouter/auto".into(),
        efforts: vec!["high".into()],
        fast: false,
    };
    profile.current.select(&model);
    profile.options.push(model);
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    settle(&mut rt);
    assert!(rect(&rt, "status-divider").is_none() && rect(&rt, "status-fast").is_none());
    assert!(rt.elements().iter().any(|e| {
        e.key.as_deref() == Some("status-model") && e.text.as_deref() == Some("auto")
    }));
    assert!(rt.elements().iter().any(|e| {
        e.key.as_deref() == Some("status-effort") && e.text.as_deref() == Some("High")
    }));
    press(&mut rt, "session-options");
    assert!(rt.elements().iter().all(|e| {
        !e.text
            .as_deref()
            .unwrap_or_default()
            .to_ascii_lowercase()
            .contains("openrouter")
    }));
    press(&mut rt, "restore-options");
    assert!(rect(&rt, "save-options").is_some());
    assert!(
        rt.elements()
            .iter()
            .all(|e| { !e.text.as_deref().unwrap_or_default().contains("切换将开启") })
    );
}

#[test]
fn single_header_keeps_identity_meter_fast_and_action_under_resize() {
    use super::activity_tests::rect;
    for (state, paused, waiting) in [
        ("", false, false),
        ("", false, true),
        ("running", false, true),
        ("finishing", false, false),
        ("", true, false),
        ("suspended", true, true),
        ("", true, true),
        ("pausing", true, true),
    ] {
        for (width, dpi) in [(740., 1.), (740., 1.5), (1100., 2.)] {
            let mut s = status_fixture(state, paused, waiting);
            s.groups[1].agent = "DESKTOP-LONG-HOST-NAME-0a3ce3cf".into();
            let profile = s.profile.as_mut().unwrap();
            profile.current.model = "gpt-6.3-astra-long-model-identifier".repeat(2);
            s.usage = crate::wire::Usage::new(258400, 258400);
            let mut rt = Runtime::new(s, view, (width, 535.), Env::new(true, dpi));
            settle(&mut rt);
            if width == 740. && dpi > 1. {
                super::sidebar_size_tests::move_split(&mut rt, 150., 244.);
            }
            let bar = rect(&rt, "top").unwrap();
            assert_eq!(bar[3], CHAT_HEADER);
            assert_eq!(rect(&rt, "header-divider").unwrap()[1], bar[1] + bar[3]);
            assert!(rect(&rt, "session-status").is_none());
            assert!(rect(&rt, "session-state").is_none());
            assert!(rect(&rt, "header-connection").is_none());
            assert!(rect(&rt, "header-waiting").is_none());
            let mut prev = bar[0];
            for key in [
                "header-agent",
                "header-session",
                "edit-appearance",
                "status-model",
                "status-effort",
                "status-fast",
                "context-meter",
                "context-percent",
                "session-toggle",
            ] {
                let b = rect(&rt, key).unwrap();
                assert!(
                    b[0] >= prev - 1.
                        && b[2] > 12.
                        && b[0] + b[2] <= bar[0] + bar[2] + 1.
                        && b[1] >= bar[1]
                        && b[1] + b[3] <= bar[1] + bar[3] + 1.,
                    "{state} {width} {dpi} {key} {b:?} previous={prev} bar={bar:?}"
                );
                prev = b[0] + b[2];
            }
            let button = rt
                .elements()
                .into_iter()
                .find(|e| e.key.as_deref() == Some("session-toggle"))
                .unwrap();
            assert_eq!(button.disabled, state == "pausing");
            assert_eq!(&button.rect[2..], &[CONTROL_SMALL, CONTROL_SMALL]);
            let glyph = if state == "pausing" {
                "session-pausing"
            } else if paused {
                "session-resume-icon"
            } else {
                "session-pause-icon"
            };
            let [x, y, w, h] = rect(&rt, glyph).unwrap();
            assert!((x + w / 2. - button.rect[0] - CONTROL_SMALL / 2.).abs() < 1.);
            assert!((y + h / 2. - button.rect[1] - CONTROL_SMALL / 2.).abs() < 1.);
            assert_eq!(
                button.label.as_deref(),
                Some(if state == "pausing" {
                    "正在暂停…"
                } else if paused {
                    "继续"
                } else {
                    "暂停"
                })
            );
        }
    }
}

#[test]
fn busy_execution_hint_fits_above_actions_at_display_scales() {
    use super::activity_tests::rect;
    use crate::execution::{Executor, Model};
    for dpi in [1., 1.25, 1.5, 1.75, 2.] {
        for (state, waiting, dual, pi) in [
            ("running", false, false, false),
            ("", true, true, false),
            ("suspended", true, true, true),
        ] {
            let mut s = status_fixture(state, state == "suspended", waiting);
            if dual {
                let profile = s.profile.as_mut().unwrap();
                let model = Model {
                    executor: Executor::Pi,
                    id: "vendor/model".into(),
                    efforts: vec!["high".into()],
                    fast: false,
                };
                if pi {
                    profile.current.select(&model);
                }
                profile.options.push(model);
            }
            let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, dpi));
            settle(&mut rt);
            press(&mut rt, "session-options");
            let [x, y, w, h] = rect(&rt, "execution-settings").unwrap();
            let hint = rt
                .elements()
                .into_iter()
                .find(|e| e.key.as_deref() == Some("execution-next-call"))
                .unwrap();
            let [left, top, width, height] = hint.rect;
            let [tw, th] = hint.text_size.unwrap();
            assert_eq!(hint.text.unwrap().contains("切换执行器"), dual);
            assert!(left >= x + SPACE_SM - 1. && left + width <= x + w - SPACE_SM + 1.);
            assert!(tw <= width - 2. * SPACE_SM + 1. && th <= height + 1.);
            for key in ["cancel-options", "save-options"] {
                let [_, by, _, bh] = rect(&rt, key).unwrap();
                assert!(by >= top + height + SPACE_XS && by + bh <= y + h - SPACE_SM + 1.);
            }
        }
    }
}

#[test]
fn header_at_minimum_width_preserves_short_names_and_separates_long_ones() {
    use super::activity_tests::rect;
    for (width, dpi) in [
        (740., 1.),
        (792., 1.25),
        (808., 1.25),
        (854., 1.5),
        (940., 1.75),
        (1100., 2.),
    ] {
        for offline in [false, true] {
            let mut s = status_fixture("", false, false);
            let group = &mut s.groups[1];
            group.agent = "DESKTOP-EXAMPLE-0a3ce3cf".into();
            group.sessions[0].name = "main".into();
            s.select("b");
            s.control.as_mut().unwrap().online = !offline;
            s.usage = crate::wire::Usage::new(1000, 1000);
            let mut rt = Runtime::new(s, view, (width, 535.), Env::new(true, dpi));
            settle(&mut rt);
            if width == 740. {
                super::sidebar_size_tests::move_split(&mut rt, 150., 244.);
            }
            assert_eq!(rect(&rt, "header-connection").is_some(), offline);
            let title = rect(&rt, "header-session").unwrap();
            assert!(title[2] >= rune::text::advance("main", font(TYPE_TITLE, WEIGHT_TITLE)) - 1.);
            rt.update(|s, _| {
                s.groups[1].sessions[0].name = "同名会话 · 最长标题".repeat(6);
                let current = &mut s.profile.as_mut().unwrap().current;
                current.model = "long-model-identifier".repeat(3);
                current.effort = "persistent".into();
                current.fast = true;
            });
            settle(&mut rt);
            let bar = rect(&rt, "top").unwrap();
            let mut end = bar[0];
            for key in [
                "header-agent",
                "header-session",
                "edit-appearance",
                "status-model",
                "status-effort",
                "status-fast",
                "context-meter",
                "context-percent",
                "session-toggle",
            ] {
                let [x, y, w, h] = rect(&rt, key).unwrap();
                assert!(
                    x >= end - 1.
                        && w > 12.
                        && x + w <= bar[0] + bar[2] + 1.
                        && (y + h / 2. - bar[1] - bar[3] / 2.).abs() < 1.,
                    "{width} offline={offline} {key} ({x} {y} {w} {h}) prev={end} bar={bar:?}"
                );
                end = x + w;
            }
            let pencil = rect(&rt, "edit-appearance").unwrap();
            assert!(
                pencil[0] + pencil[2] <= rect(&rt, "session-options").unwrap()[0] + 1.,
                "{width} offline={offline}: {pencil:?} {:?}",
                rect(&rt, "session-options")
            );
        }
    }
}

#[test]
fn compact_header_follows_sidebar_queue_connection_and_selected_session() {
    use super::activity_tests::rect;
    let mut s = status_fixture("running", false, true);
    s.groups[1].sessions[0].waiting = 1;
    s.draft = TextEdit::new("未发送");
    let mut rt = Runtime::new(s, view, (854., 560.), Env::new(true, 1.5));
    settle(&mut rt);
    let read = |rt: &Runtime<Desktop>, key: &str| {
        rt.elements()
            .into_iter()
            .find(|e| e.key.as_deref() == Some(key))
            .and_then(|e| e.text)
    };
    assert_eq!(read(&rt, "header-agent").as_deref(), Some("远端B"));
    assert_eq!(read(&rt, "header-session").as_deref(), Some("开发"));
    assert_eq!(read(&rt, "context-percent").as_deref(), Some("9.5%"));
    let title = rect(&rt, "header-session").unwrap();
    let edit = rect(&rt, "edit-appearance").unwrap();
    assert!((edit[0] - title[0] - title[2] - SPACE_XS).abs() < 1.);
    assert!(read(&rt, "header-waiting").is_none());
    press(&mut rt, "toggle-sidebar");
    assert_eq!(read(&rt, "header-waiting").as_deref(), Some("排队 1"));
    rt.update(|s, _| s.control.as_mut().unwrap().waiting_calls.clear());
    settle(&mut rt);
    assert!(read(&rt, "header-waiting").is_none());
    rt.update(|s, _| {
        s.control = None;
        s.groups[1].sessions[0].waiting = 3;
    });
    settle(&mut rt);
    assert_eq!(read(&rt, "header-waiting").as_deref(), Some("排队 3"));
    press(&mut rt, "toggle-sidebar");
    assert!(read(&rt, "header-waiting").is_none());
    rt.update(|s, _| s.groups[1].ready = false);
    settle(&mut rt);
    assert_eq!(read(&rt, "header-connection").as_deref(), Some("离线"));
    assert_eq!(rt.state.draft.text, "未发送");
    rt.update(|s, _| s.receive(update(Some("a"), true)));
    settle(&mut rt);
    assert_eq!(read(&rt, "header-agent").as_deref(), Some("本机A"));
    assert!(read(&rt, "header-connection").is_none());
}

#[test]
fn model_and_effort_share_one_button_with_a_single_divider_before_fast() {
    use super::activity_tests::rect;
    for (width, dpi, fast, effort) in [
        (740., 1., false, "high"),
        (740., 1.25, true, "xhigh"),
        (940., 1.5, false, "high"),
        (1100., 2., true, "persistent"),
    ] {
        let mut s = status_fixture("", false, false);
        let settings = &mut s.profile.as_mut().unwrap().current;
        settings.fast = fast;
        settings.effort = effort.into();
        let mut rt = Runtime::new(s, view, (width, 535.), Env::new(true, dpi));
        settle(&mut rt);
        let [x, y, w, h] = rect(&rt, "session-options").unwrap();
        let [model, _, mw, _] = rect(&rt, "status-model").unwrap();
        let [level, _, lw, _] = rect(&rt, "status-effort").unwrap();
        let [line, top, stroke, height] = rect(&rt, "status-divider").unwrap();
        let [speed, _, sw, _] = rect(&rt, "status-fast").unwrap();
        assert!(model >= x && mw > 0. && lw > 0. && speed + sw < x + w);
        assert!((level - (model + mw) - 4.).abs() < 1.);
        assert!((line - (level + lw) - 8.).abs() < 1.);
        assert!((speed - (line + stroke) - 8.).abs() < 1.);
        assert_eq!((stroke, height), (1., 12.));
        assert!((top + height / 2. - (y + h / 2.)).abs() < 1.);
        let elements = rt.elements();
        assert!(!elements.iter().any(|e| e.text.as_deref() == Some("·")));
        let item = |k: &str| {
            elements
                .iter()
                .find(|e| e.key.as_deref() == Some(k))
                .unwrap()
        };
        assert_eq!(item("status-divider").fill, c(COLOR_OUTLINE));
        assert_eq!(item("status-effort").text_color, Some(c(QUIET)));
        assert_eq!(
            item("status-fast").text.as_deref(),
            Some(if fast { "Fast 开" } else { "Fast 关" })
        );
        for target in [
            "status-model",
            "status-effort",
            "status-divider",
            "status-fast",
        ] {
            press(&mut rt, target);
            assert!(rt.state.editor.is_some(), "{target}");
            key(&mut rt, Key::Escape);
            assert!(rt.state.editor.is_none());
        }
    }
}

#[test]
fn pause_wait_resume_and_offline_share_one_icon_slot() {
    use super::activity_tests::rect;
    let mut s = status_fixture("running", false, true);
    let (ctl, rx) = Control::new(s.cfg.clone(), true);
    ctl.panel_access(true);
    assert!(matches!(rx.try_recv(), Ok(Action::Unlock)));
    s.ctl = ctl;
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.5));
    settle(&mut rt);
    let positions = |rt: &Runtime<Desktop>| {
        ["session-options", "context-usage", "session-toggle"].map(|key| rect(rt, key).unwrap())
    };
    let original = positions(&rt);
    let check = |rt: &Runtime<Desktop>, glyph: &str, caption: &str, enabled: bool| {
        let items = rt.elements();
        let button = items
            .iter()
            .find(|e| e.key.as_deref() == Some("session-toggle"))
            .unwrap();
        assert_eq!(positions(rt), original);
        assert_eq!(button.label.as_deref(), Some(caption));
        assert_eq!(button.focusable, enabled);
        assert_eq!(button.disabled, !enabled);
        assert!(
            button
                .help
                .as_deref()
                .is_some_and(|hint| hint.contains(caption))
        );
        assert!(rect(rt, glyph).is_some());
        assert!(!items.iter().any(|e| e.text.as_deref() == Some(caption)));
    };
    check(&rt, "session-pause-icon", "暂停", true);
    press(&mut rt, "session-toggle");
    assert!(matches!(
        rx.try_recv(),
        Ok(Action::Pause { pause: true, .. })
    ));
    check(&rt, "session-pausing", "正在暂停…", false);
    press(&mut rt, "session-toggle");
    assert!(rx.try_recv().is_err());
    rt.update(|s, _| {
        s.working = false;
        s.pausing = false;
        s.control = status_fixture("suspended", true, true).control;
    });
    settle(&mut rt);
    check(&rt, "session-resume-icon", "继续", true);
    press(&mut rt, "session-toggle");
    assert!(matches!(
        rx.try_recv(),
        Ok(Action::Pause { pause: false, .. })
    ));
    rt.update(|s, _| {
        s.working = false;
        s.control.as_mut().unwrap().online = false;
    });
    settle(&mut rt);
    check(&rt, "session-resume-icon", "继续", false);
    press(&mut rt, "session-toggle");
    assert!(rx.try_recv().is_err());
}

#[test]
fn settings_popovers_preserve_pause_and_resume_buttons() {
    for paused in [false, true] {
        let mut s = status_fixture(if paused { "suspended" } else { "running" }, paused, false);
        let (ctl, rx) = Control::new(s.cfg.clone(), true);
        ctl.panel_access(true);
        assert!(matches!(rx.try_recv(), Ok(Action::Unlock)));
        s.ctl = ctl;
        let mut rt = Runtime::new(s, view, (940., 680.), Env::new(true, 1.5));
        settle(&mut rt);
        let appearance = |rt: &Runtime<Desktop>| {
            let entries = rt.elements();
            let b = entries
                .iter()
                .find(|e| e.key.as_deref() == Some("session-toggle"))
                .unwrap();
            let caption = if paused { "继续" } else { "暂停" };
            assert_eq!(b.label.as_deref(), Some(caption));
            let glyph = if paused {
                "session-resume-icon"
            } else {
                "session-pause-icon"
            };
            let symbol = entries
                .iter()
                .find(|e| e.key.as_deref() == Some(glyph))
                .unwrap();
            (
                b.rect,
                b.radius,
                b.fill,
                b.effective_fill,
                b.border_color,
                b.opacity,
                symbol.rect,
                symbol.text_color,
            )
        };
        let original = appearance(&rt);
        assert!(original.4.is_some());
        for trigger in ["session-options", "context-usage"] {
            press(&mut rt, trigger);
            assert!(rt.state.editor.is_some() || rt.state.usage_open);
            assert_eq!(appearance(&rt), original);
            if trigger == "session-options" {
                press(&mut rt, "choose-effort");
                assert_eq!(appearance(&rt), original);
            }
            // This click dismisses the menu. It must not pause or resume a job.
            press(&mut rt, "session-toggle");
            assert!(rt.state.editor.is_none() && !rt.state.usage_open && !rt.state.working);
            assert!(rx.try_recv().is_err());
            rt.pointer_move(1., 1.);
            settle(&mut rt);
            assert_eq!(appearance(&rt), original);
        }
        press(&mut rt, "session-toggle");
        assert!(matches!(rx.try_recv(),Ok(Action::Pause{pause,..}) if pause != paused));
    }
}
