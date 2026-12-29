use activity_tests::{press, rect, settle};
use rewire_core::host::{Frame, Quota, Source, Space, System};
use rune::{Env, Key, KeyEvent, Runtime};

fn sample(os: System) -> Arc<Frame> {
    const GB: u64 = 1 << 30;
    Arc::new(Frame {
        os,
        history: [
            16, 13, 15, 21, 19, 25, 44, 54, 32, 19, 23, 32, 33, 18, 20, 26, 24, 21, 32, 74, 67, 42,
            37, 24, 27, 21, 22, 16, 19, 26, 24,
        ]
        .into_iter()
        .enumerate()
        .map(|(i, v)| {
            (
                Some(v),
                Some(if i < 10 {
                    44 + i as u8 / 2
                } else if i < 20 {
                    50
                } else {
                    56
                }),
            )
        })
        .collect(),
        memory: Some(Space(18 * GB, 32 * GB)),
        swap: (os == System::Linux).then_some(Space(3 * GB / 2, 8 * GB)),
        volumes: vec![("system".into(), Space(186 * GB, 500 * GB))],
        quota: Quota {
            tag: Some("AC42E358".into()),
            state: Source::Chatgpt,
            remaining: Some(68),
            reset: Some(1798698600),
            updated: Some(1798208160),
        },
    })
}
#[cfg(feature = "ui-preview")]
pub(super) fn example(s: &mut Desktop, os: System) {
    s.groups[1].agent_version = Some(VERSION.into());
    host_ui::open(s, "m1");
    s.host.as_mut().unwrap().data = Some(Ok(sample(os)));
}
#[test]
fn host_highlight_spans_both_buttons_and_the_trailing_padding() {
    let (mut s, _rx) = fixture();
    s.receive(update(Some("a"), true));
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    rt.set_srgb_blend(false);
    settle(&mut rt);
    for (row, more) in [("agent-a", "host-more-a"), ("agent-b", "host-more-b")] {
        let area = rect(&rt, row).unwrap();
        let [x, y, w, h] = area;
        let trigger = rect(&rt, more).unwrap();
        assert!(trigger[0] + trigger[2] < x + w);
        let check = |rt: &Runtime<Desktop>, color: &str| {
            let expected = c(color).premul(1.);
            assert!(
                rt.instances().iter().any(|i| i.rect == area
                    && i.fill
                        .iter()
                        .zip(expected)
                        .all(|(a, b)| (a - b).abs() < 0.0001)),
                "{row} {color}"
            );
        };
        for px in [x + 20., trigger[0] + trigger[2] / 2., x + w - 1.] {
            rt.pointer_move(px, y + h / 2.);
            settle(&mut rt);
            check(&rt, COLOR_HOVER);
        }
        rt.pointer_move(1., 1.);
        settle(&mut rt);
        check(&rt, SIDEBAR);
        press(&mut rt, more);
        assert!(rect(&rt, "folder-new-session").is_some());
        assert!(rect(&rt, "folder-new").is_none());
        assert!(rect(&rt, "project-new").is_none());
        press(&mut rt, "host-status");
        rt.pointer_move(1., 1.);
        settle(&mut rt);
        check(&rt, CHAT_NAV_FILL);
    }
}
#[test]
fn host_version_follows_the_registration_even_before_samples_arrive() {
    let (mut s, _rx) = fixture();
    s.receive(update(Some("a"), true));
    for group in &mut s.groups {
        group.agent = "同名工作站".repeat(12);
    }
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.25));
    settle(&mut rt);
    let check = |rt: &Runtime<Desktop>, expected: &str| {
        let nodes = rt.elements();
        let version = nodes
            .iter()
            .find(|n| n.key.as_deref() == Some("host-version"))
            .unwrap();
        assert_eq!(version.text.as_deref(), Some(expected));
        let title = rect(rt, "host-title").unwrap();
        assert!(title[0] + title[2] <= version.rect[0] && version.rect[0] + version.rect[2] < 740.);
    };
    press(&mut rt, "host-more-b");
    press(&mut rt, "host-status");
    check(&rt, "代理 v0.23.3");
    rt.update(|s, _| s.groups[1].agent_version = None);
    settle(&mut rt);
    check(&rt, "代理版本未知");
    rt.update(|s, _| {
        s.groups[1].agent_version = Some("0.24.1".into());
        s.groups.reverse();
    });
    settle(&mut rt);
    check(&rt, "代理 v0.24.1");
    press(&mut rt, "host-more-a");
    press(&mut rt, "host-status");
    check(&rt, &format!("代理 v{VERSION}"));
}
#[test]
fn host_details_use_the_main_page_and_preserve_the_original_chat() {
    for (size, scale) in [
        ((740., 535.), 1.),
        ((740., 535.), 1.25),
        ((940., 680.), 1.5),
        ((1380., 780.), 2.),
    ] {
        let (mut s, rx) = fixture();
        s.receive(update(Some("a"), true));
        s.draft = TextEdit::new("未发送的文字");
        s.draft.set_selection(0, "未发送".len());
        let mut rt = Runtime::new(s, view, size, Env::new(true, scale));
        settle(&mut rt);
        let old = rect(&rt, "editor").unwrap();
        let rail = rect(&rt, "sidebar").unwrap();
        press(&mut rt, "host-more-b");
        press(&mut rt, "host-status");
        let target = rt.state.host.as_ref().unwrap().id.clone();
        assert_eq!(target.as_ref(), "b");
        assert!(!rt.state.in_chat() && !rt.state.can_send());
        assert!(rect(&rt, "editor").is_none() && rect(&rt, "host-panel").is_none());
        assert_eq!(rect(&rt, "sidebar").unwrap(), rail);
        let area = rect(&rt, "host-page").unwrap();
        let main = rect(&rt, "main-panel").unwrap();
        assert_eq!(area[0], main[0]);
        assert_eq!(area[2], main[2]);
        assert_eq!(area[1] + area[3], main[1] + main[3]);
        let back = rect(&rt, "host-back").unwrap();
        rt.update(|s, _| s.receive(Event::Host(target, Ok(sample(System::Linux)))));
        settle(&mut rt);
        let form = rect(&rt, "host-scroll-b").unwrap();
        assert!(
            rt.elements()
                .iter()
                .filter_map(|e| e.text.as_deref())
                .all(|text| !text.contains("每 2 秒更新")
                    && !text.contains("采样中")
                    && !text.contains("近 60 秒"))
        );
        assert_eq!(rect(&rt, "host-back").unwrap(), back);
        for key in [
            "host-cpu",
            "host-ram",
            "host-swap-bar",
            "host-disk-0-bar",
            "host-remaining",
            "host-quota-bar",
        ] {
            let item = rect(&rt, key).unwrap_or_else(|| panic!("missing {key}"));
            assert!(
                item[0] >= form[0]
                    && item[1] >= form[1]
                    && item[0] + item[2] <= form[0] + form[2] + 1.
                    && item[1] + item[3] <= form[1] + form[3] + 1.,
                "{key} {item:?} outside {form:?}"
            );
        }
        assert!(rect(&rt, "host-cpu").unwrap()[2] > 200.);
        press(&mut rt, "host-ram");
        assert_eq!(rt.state.selected, "a");
        assert!(rt.state.host.is_some());
        press(&mut rt, "host-back");
        assert!(rt.state.in_chat());
        assert_eq!(rect(&rt, "editor").unwrap(), old);
        assert_eq!(rt.state.draft.text, "未发送的文字");
        assert_eq!(rt.state.draft.focus, "未发送".len());
        assert!(rx.try_recv().is_err());
    }
}
#[test]
fn host_switches_ignore_late_replies_and_session_click_opens_that_draft() {
    let (mut s, rx) = fixture();
    s.receive(update(Some("a"), true));
    s.draft = TextEdit::new("原会话");
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    settle(&mut rt);
    press(&mut rt, "host-more-b");
    press(&mut rt, "host-status");
    let old = rt.state.host.as_ref().unwrap().id.clone();
    press(&mut rt, "host-more-a");
    press(&mut rt, "host-status");
    let current = rt.state.host.as_ref().unwrap().id.clone();
    assert_eq!(current.as_ref(), "a");
    rt.update(|s, _| s.receive(Event::Host(old, Ok(sample(System::Linux)))));
    assert!(rt.state.host.as_ref().unwrap().data.is_none());
    rt.update(|s, _| s.receive(Event::Host(current.clone(), Ok(sample(System::Windows)))));
    settle(&mut rt);
    assert!(rect(&rt, "host-swap").is_none());
    assert!(rect(&rt, "host-remaining").is_some());
    rt.update(|s, _| s.receive(Event::Host(current.clone(), Err("主机离线".into()))));
    settle(&mut rt);
    assert!(rect(&rt, "host-cpu").is_none() && rect(&rt, "host-unavailable").is_some());
    press(&mut rt, "item-b");
    assert!(rt.state.in_chat());
    assert_eq!(rt.state.selected, "b");
    assert!(rt.state.draft.text.is_empty());
    assert_eq!(rt.state.drafts["a"].edit.text, "原会话");
    assert!(matches!(rx.try_recv(),Ok(Action::Open(id)) if id=="b"));
    rt.update(|s, _| s.receive(update(Some("b"), true)));
    press(&mut rt, "host-more-a");
    press(&mut rt, "host-status");
    rt.update(|s, _| s.receive(Event::Host(current, Ok(sample(System::Windows)))));
    assert!(rt.state.host.as_ref().unwrap().data.is_none());
    rt.key(KeyEvent {
        key: Key::Escape,
        mods: Default::default(),
    });
    settle(&mut rt);
    assert!(rt.state.in_chat() && rt.state.selected == "b");
    press(&mut rt, "host-more-b");
    press(&mut rt, "host-status");
    press(&mut rt, "item-a");
    assert!(rt.state.in_chat() && rt.state.selected == "a");
    assert_eq!(rt.state.draft.text, "原会话");
}
#[test]
fn host_navigation_respects_unsaved_settings_and_new_session() {
    let (mut s, _rx) = fixture();
    s.receive(update(Some("a"), true));
    s.enter_settings();
    s.name = TextEdit::new("未保存");
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    settle(&mut rt);
    press(&mut rt, "host-more-b");
    press(&mut rt, "host-status");
    assert!(rt.state.dirty() && rt.state.host.is_none());
    press(&mut rt, "stay");
    assert!(rt.state.settings && rt.state.dirty());
    press(&mut rt, "host-more-b");
    press(&mut rt, "host-status");
    press(&mut rt, "discard");
    assert!(rt.state.host.is_some() && !rt.state.settings);
    let back = rect(&rt, "host-back").unwrap();
    press(&mut rt, "settings");
    assert!(rt.state.host.is_none() && rt.state.settings);
    assert_eq!(back[1], rect(&rt, "back").unwrap()[1]);
    press(&mut rt, "host-more-b");
    press(&mut rt, "host-status");
    press(&mut rt, "host-more-a");
    press(&mut rt, "folder-new-session");
    assert!(rt.state.host.is_none() && rt.state.appearance.is_some());
}
