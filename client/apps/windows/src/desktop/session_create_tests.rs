use super::caption_tests::{key, press, settle};
use rune::{Env, Key, Runtime};

fn bounds(rt: &Runtime<Desktop>, k: &str) -> [f32; 4] {
    rt.elements()
        .iter()
        .find(|el| el.key.as_deref() == Some(k))
        .unwrap_or_else(|| panic!("missing {k}"))
        .rect
}
fn change(rt: &mut Runtime<Desktop>, name: &str) {
    rt.update(|s, _| s.appearance.as_mut().unwrap().name = TextEdit::new(name));
    settle(rt);
}

#[test]
fn remote_creation_uses_the_clicked_host_after_sort_and_preserves_the_local_draft() {
    let (mut s, rx) = fixture();
    s.receive(update(Some("a"), true));
    s.draft = TextEdit::new("留在本机");
    s.groups[0].sessions[0].name = "会话 03".into();
    s.groups[1].sessions[0].name = "会话 02".into();
    s.groups[0].agent = "同名电脑".into();
    s.groups[1].agent = "同名电脑".into();
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.25));
    settle(&mut rt);
    let host = bounds(&rt, "host-fold-b");
    let more = bounds(&rt, "host-more-b");
    assert!(host[0] + host[2] <= more[0] + 1.);
    press(&mut rt, "host-more-b");
    press(&mut rt, "folder-new-session");
    assert!(rt.state.host.is_none());
    assert_eq!(rt.state.appearance.as_ref().unwrap().name.text, "会话 03");
    rt.update(|s, _| s.groups.reverse());
    settle(&mut rt);
    key(&mut rt, Key::Enter);
    assert!(
        matches!(rx.try_recv(), Ok(Action::CreateSession {target, name, icon})
        if target.owner == "b" && target.remote_binding.as_deref() == Some("remote-b")
            && name == "会话 03" && icon == "chat")
    );
    assert!(rx.try_recv().is_err());
    let mut result = update(Some("b"), true);
    if let Event::Chat(page, _, _) = &mut result {
        let mut created = page.groups[1].sessions[0].clone();
        created.id = "remote-new".into();
        created.main = false;
        created.name = "会话 03".into();
        page.groups[1].sessions.push(created);
        page.view.as_mut().unwrap().id = "remote-new".into();
    }
    rt.update(|s, _| s.receive(result));
    assert_eq!(rt.state.selected, "remote-new");
    assert_eq!(rt.state.drafts["a"].edit.text, "留在本机");
    assert!(rt.state.appearance.is_none());
}

#[test]
fn remote_dialog_resolves_existing_names_only_on_that_computer_and_rejects_reconnect() {
    let (mut s, rx) = fixture();
    s.receive(update(Some("a"), true));
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    settle(&mut rt);
    press(&mut rt, "host-more-b");
    press(&mut rt, "folder-new-session");
    change(&mut rt, "开发");
    bounds(&rt, "create-match");
    press(&mut rt, "create");
    assert!(matches!(rx.try_recv(),Ok(Action::Open(id)) if id == "b"));
    rt.update(|s, _| s.receive(update(Some("b"), true)));
    settle(&mut rt);
    press(&mut rt, "host-more-b");
    press(&mut rt, "folder-new-session");
    rt.update(|s, _| s.groups[1].create_binding = Some("replacement".into()));
    settle(&mut rt);
    bounds(&rt, "create-note");
    key(&mut rt, Key::Enter);
    assert!(rx.try_recv().is_err());
    key(&mut rt, Key::Escape);
    for (ready, binding) in [
        (false, Some("old".into())),
        (true, None),
        (true, Some(String::new())),
    ] {
        rt.update(|s, _| {
            s.groups[1].ready = ready;
            s.groups[1].create_binding = binding;
        });
        settle(&mut rt);
        press(&mut rt, "host-more-b");
        bounds(&rt, "host-status");
        press(&mut rt, "folder-new-session");
        assert!(rt.state.appearance.is_none());
        assert!(rx.try_recv().is_err());
        key(&mut rt, Key::Escape);
        bounds(&rt, "host-more-a");
    }
}

#[test]
fn create_dialog_leaves_sidebar_in_place_and_cancels_without_touching_drafts() {
    for scale in [1., 1.25, 1.5, 2.] {
        let (mut s, rx) = fixture();
        s.receive(update(Some("b"), true));
        s.draft = TextEdit::new("另一台机器的草稿");
        let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, scale));
        settle(&mut rt);
        let before = bounds(&rt, "item-a");
        press(&mut rt, "host-more-a");
        press(&mut rt, "folder-new-session");
        assert_eq!(bounds(&rt, "item-a"), before);
        let [x, y, w, h] = bounds(&rt, "create-card");
        assert!(
            (x + w / 2. - 370.).abs() <= 1.
                && (y + h / 2. - 267.5).abs() <= 1.
                && h < 360.
                && w >= 380.,
            "card {x} {y} {w} {h}"
        );
        assert!(bounds(&rt, "create-field")[2] >= 295.);
        assert!(bounds(&rt, "session-name")[2] >= 220.);
        let e = rt.state.appearance.as_ref().unwrap();
        assert_eq!(&e.name.text, "会话 02");
        assert!(!e.name.focused);
        assert_eq!(e.name.anchor, e.name.focus);
        press(&mut rt, "session-name");
        assert!(rt.state.appearance.as_ref().unwrap().name.focused);
        press(&mut rt, "create-more");
        press(&mut rt, "appearance-group-4");
        press(&mut rt, "appearance-icon-compass");
        change(&mut rt, &"文".repeat(65));
        let [l, t, w, h] = bounds(&rt, "create-card");
        assert!(
            l >= 0. && t >= 0. && l + w <= 740. && t + h <= 535.,
            "expanded card {l} {t} {w} {h}"
        );
        assert!(bounds(&rt, "create-cancel")[1] + 32. <= t + h);
        assert!(
            !rt.elements()
                .iter()
                .any(|e| e.key.as_deref() == Some("create"))
        );
        key(&mut rt, Key::Escape);
        assert!(rt.state.appearance.is_none());
        assert_eq!(rt.state.selected, "b");
        assert_eq!(rt.state.draft.text, "另一台机器的草稿");
        assert_eq!(bounds(&rt, "item-a"), before);
        assert!(rx.try_recv().is_err());
    }
}
#[test]
fn create_dialog_enter_uses_available_number_and_never_sends_a_message() {
    let (mut s, rx) = fixture();
    s.receive(update(Some("b"), true));
    s.groups[0].sessions[0].name = "会话 02".into();
    s.groups[1].sessions[0].name = "会话 03".into();
    s.draft = TextEdit::new("不发送");
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    settle(&mut rt);
    press(&mut rt, "host-more-a");
    press(&mut rt, "folder-new-session");
    key(&mut rt, Key::Enter);
    assert!(
        matches!(rx.try_recv(),Ok(Action::CreateSession{target,name,icon}) if target.remote_binding.is_none() && target.owner=="a" && name=="会话 03" && icon=="chat")
    );
    key(&mut rt, Key::Enter);
    key(&mut rt, Key::Escape);
    assert!(rt.state.working && rt.state.appearance.is_some());
    assert!(rx.try_recv().is_err());
    rt.update(|s, _| s.receive(update(Some("a"), true)));
    settle(&mut rt);
    assert!(rt.state.appearance.is_none());
    assert_eq!(rt.state.selected, "a");
    assert_eq!(rt.state.drafts["b"].edit.text, "不发送");
}
#[test]
fn create_dialog_shared_library_folds_and_keeps_choice_after_failed_request() {
    let (mut s, rx) = fixture();
    s.receive(update(Some("a"), true));
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.5));
    settle(&mut rt);
    press(&mut rt, "host-more-a");
    press(&mut rt, "folder-new-session");
    change(&mut rt, "  研发 · 评审  ");
    press(&mut rt, "create-more");
    press(&mut rt, "appearance-group-4");
    press(&mut rt, "appearance-icon-compass");
    press(&mut rt, "create-more");
    bounds(&rt, "appearance-icon-compass");
    press(&mut rt, "create");
    assert!(
        matches!(rx.try_recv(),Ok(Action::CreateSession{target,name,icon}) if target.remote_binding.is_none() && target.owner=="a"&&name=="研发 · 评审"&&icon=="compass")
    );
    rt.update(|s, _| {
        s.receive(Event::SyncError("失败测试".into(), true));
        s.receive(update(Some("a"), false));
    });
    settle(&mut rt);
    bounds(&rt, "create-note");
    assert_eq!(
        rt.state.appearance.as_ref().unwrap().name.text.trim(),
        "研发 · 评审"
    );
    press(&mut rt, "create");
    assert!(matches!(rx.try_recv(),Ok(Action::CreateSession{icon,..}) if icon=="compass"));
}
#[test]
fn create_dialog_matches_only_local_name_or_original_key_and_never_overwrites() {
    for lookup in ["审核", "旧名称"] {
        let (mut s, rx) = fixture();
        s.receive(update(Some("b"), true));
        let entry = &mut s.groups[0].sessions[0];
        entry.key = Some("旧名称".into());
        entry.name = "审核".into();
        entry.icon = "book".into();
        let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
        settle(&mut rt);
        press(&mut rt, "host-more-a");
        press(&mut rt, "folder-new-session");
        press(&mut rt, "appearance-icon-code");
        change(&mut rt, lookup);
        bounds(&rt, "create-match");
        assert!(
            !rt.elements()
                .iter()
                .any(|e| e.key.as_deref() == Some("create-quick"))
        );
        press(&mut rt, "create");
        assert!(matches!(rx.try_recv(),Ok(Action::Open(id)) if id=="a"));
        assert!(rx.try_recv().is_err());
        assert_eq!(rt.state.groups[0].sessions[0].icon, "book");
    }
}
#[test]
fn create_dialog_upload_uses_one_request_and_rejects_ambiguous_or_stale_target() {
    let (mut s, rx) = fixture();
    s.receive(update(Some("a"), true));
    let mut other = s.groups[0].sessions[0].clone();
    other.id = "c".into();
    s.groups[0].sessions.push(other);
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    settle(&mut rt);
    press(&mut rt, "host-more-a");
    press(&mut rt, "folder-new-session");
    for invalid in ["开发", " ", "x\u{202e}y"] {
        change(&mut rt, invalid);
        assert!(
            !rt.elements()
                .iter()
                .any(|e| e.key.as_deref() == Some("create"))
        );
        key(&mut rt, Key::Enter);
        assert!(rx.try_recv().is_err());
    }
    change(&mut rt, "自选图片");
    press(&mut rt, "appearance-upload");
    rt.resolve_file_dialog(Some(
        std::path::Path::new(env!("CARGO_MANIFEST_DIR"))
            .ancestors()
            .nth(2)
            .unwrap()
            .join("assets/rewire.png"),
    ))
    .unwrap();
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
    super::appearance_tests::check_uploaded_icon(&rt, true);
    press(&mut rt, "create-more");
    super::appearance_tests::check_uploaded_icon(&rt, true);
    press(&mut rt, "appearance-icon-code");
    super::appearance_tests::check_uploaded_icon(&rt, false);
    press(&mut rt, "create-more");
    super::appearance_tests::check_uploaded_icon(&rt, false);
    press(&mut rt, "appearance-custom");
    super::appearance_tests::check_uploaded_icon(&rt, true);
    assert!(rx.try_recv().is_err());
    rt.update(|s, _| s.groups[0].sessions[0].id = "changed".into());
    settle(&mut rt);
    assert!(
        !rt.elements()
            .iter()
            .any(|e| e.key.as_deref() == Some("create"))
    );
    rt.update(|s, _| s.groups[0].sessions[0].id = "a".into());
    settle(&mut rt);
    press(&mut rt, "create");
    assert!(
        matches!(rx.try_recv(),Ok(Action::CreateSession{target,name,icon}) if target.remote_binding.is_none() && target.owner=="a" && name=="自选图片" && icon.starts_with("rgba36:") && icon.len()==6919)
    );
    assert!(rx.try_recv().is_err());
}
