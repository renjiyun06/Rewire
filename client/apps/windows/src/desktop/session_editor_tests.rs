use super::activity_tests::rect;
use super::caption_tests::{key, press, settle};
use rune::{Env, Key, KeyEvent, Runtime};

#[test]
fn editing_and_creation_share_the_same_compact_and_expanded_layout() {
    for scale in [1., 1.25, 1.5, 2.] {
        let (mut s, rx) = fixture();
        s.receive(page_with_image("robot"));
        s.draft = TextEdit::new("未发出的草稿");
        let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, scale));
        settle(&mut rt);
        press(&mut rt, "host-more-a");
        press(&mut rt, "folder-new-session");
        let compact = rect(&rt, "create-card").unwrap();
        let field = rect(&rt, "create-field").unwrap();
        let quick = rect(&rt, "create-quick").unwrap();
        press(&mut rt, "create-more");
        let expanded = rect(&rt, "create-card").unwrap();
        press(&mut rt, "create-close");
        press(&mut rt, "edit-appearance");
        let name = &rt.state.appearance.as_ref().unwrap().name;
        assert!(!name.focused && name.text == "开发");
        assert_eq!(name.anchor, name.focus);
        assert_eq!(rect(&rt, "appearance-card"), Some(compact));
        assert_eq!(rect(&rt, "appearance-field"), Some(field));
        assert_eq!(rect(&rt, "appearance-quick"), Some(quick));
        assert!(rect(&rt, "appearance-icon-robot").is_some());
        assert!(rect(&rt, "appearance-group-2").is_none());
        assert!(rect(&rt, "appearance-save").is_none());
        assert!(
            rt.elements()
                .iter()
                .any(|e| e.text.as_deref() == Some("本机 · 本机A"))
        );
        key(&mut rt, Key::Enter);
        assert!(rx.try_recv().is_err());
        press(&mut rt, "appearance-more");
        assert_eq!(rect(&rt, "appearance-card"), Some(expanded));
        assert!(rect(&rt, "appearance-icon-robot").is_some());
        press(&mut rt, "appearance-group-4");
        press(&mut rt, "appearance-icon-compass");
        press(&mut rt, "appearance-more");
        assert_eq!(rect(&rt, "appearance-card"), Some(compact));
        assert!(rect(&rt, "appearance-icon-compass").is_some());
        assert!(rect(&rt, "appearance-save").is_some());
        press(&mut rt, "appearance-close");
        assert!(rt.state.appearance.is_none() && rx.try_recv().is_err());
        assert_eq!(rt.state.draft.text, "未发出的草稿");
        assert_eq!(rt.state.groups[0].sessions[0].icon, "robot");
    }
}

#[test]
fn edit_enter_updates_the_remote_session_even_if_a_local_name_matches() {
    let (mut s, rx) = fixture();
    s.receive(update(Some("b"), true));
    s.groups[0].sessions[0].name = "同名".into();
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    settle(&mut rt);
    press(&mut rt, "menu-session");
    press(&mut rt, "menu-appearance");
    assert!(
        rt.elements()
            .iter()
            .any(|e| e.text.as_deref() == Some("远程 · 远端B"))
    );
    assert!(!rt.state.appearance.as_ref().unwrap().name.focused);
    press(&mut rt, "appearance-name");
    rt.update(|s, _| {
        let name = &mut s.appearance.as_mut().unwrap().name;
        assert!(name.focused);
        name.set_selection(0, name.text.len());
        name.insert_user(&"文".repeat(65));
    });
    settle(&mut rt);
    assert!(
        rt.elements()
            .iter()
            .any(|e| e.text.as_deref() == Some("65 / 64"))
    );
    assert!(rect(&rt, "appearance-save").is_none());
    key(&mut rt, Key::Enter);
    assert!(rx.try_recv().is_err());
    press(&mut rt, "appearance-name");
    rt.update(|s, _| {
        let name = &mut s.appearance.as_mut().unwrap().name;
        assert!(name.focused);
        name.set_selection(0, name.text.len());
        name.insert_user("同名");
    });
    settle(&mut rt);
    assert!(rect(&rt, "create-match").is_none());
    assert!(rect(&rt, "appearance-save").is_some());
    assert_eq!(rt.state.appearance.as_ref().unwrap().name.text, "同名");
    key(&mut rt, Key::Enter);
    assert!(
        matches!(rx.try_recv(),Ok(Action::Appearance{id,binding,version:0,name,icon})
        if id=="b"&&binding=="binding/b"&&name=="同名"&&icon=="chat")
    );
    key(&mut rt, Key::Enter);
    assert!(rx.try_recv().is_err());
}

#[test]
fn appearance_follows_id_and_keeps_draft() {
    let (mut s, rx) = fixture();
    s.receive(update(Some("a"), true));
    s.draft = TextEdit::new("保留草稿");
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    settle(&mut rt);
    press(&mut rt, "edit-appearance");
    press(&mut rt, "appearance-more");
    press(&mut rt, "appearance-icon-star");
    rt.update(|s, _| s.appearance.as_mut().unwrap().name = TextEdit::new("  进度 · 01  "));
    settle(&mut rt);
    press(&mut rt, "appearance-save");
    assert!(
        matches!(rx.try_recv(),Ok(Action::Appearance{id,binding,version:0,name,icon}) if id=="a"&&binding=="binding/a"&&name=="进度 · 01"&&icon=="star")
    );
    rt.update(|s, _| {
        let mut ok = update(Some("a"), true);
        if let Event::Chat(p, _, _) = &mut ok {
            let t = &mut p.groups[0].sessions[0];
            t.name = "进度 · 01".into();
            t.icon = "star".into();
            t.appearance_version = Some(1);
        }
        s.receive(ok);
    });
    settle(&mut rt);
    assert!(rt.state.appearance.is_none());
    assert_eq!(rt.state.heading, "本机A · 进度 · 01");
    assert_eq!(rt.state.draft.text, "保留草稿");
    assert_eq!(rt.state.turns[0].id, "call-a");
    assert_eq!(rt.state.selected, "a");
}
#[test]
fn stale_or_empty_appearance_never_sends() {
    let (mut s, rx) = fixture();
    s.receive(update(Some("b"), true));
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    settle(&mut rt);
    press(&mut rt, "menu-session");
    press(&mut rt, "menu-appearance");
    press(&mut rt, "appearance-icon-code");
    rt.update(|s, _| s.appearance.as_mut().unwrap().name = TextEdit::new("  "));
    settle(&mut rt);
    assert!(
        !rt.elements()
            .iter()
            .any(|e| e.key.as_deref() == Some("appearance-save"))
    );
    rt.update(|s, _| {
        s.appearance.as_mut().unwrap().name = TextEdit::new("其他名称");
        let mut page = update(Some("b"), false);
        if let Event::Chat(p, _, _) = &mut page {
            p.groups[1].sessions[0].appearance_version = Some(2);
        }
        s.receive(page);
    });
    settle(&mut rt);
    assert!(
        !rt.elements()
            .iter()
            .any(|e| e.key.as_deref() == Some("appearance-save"))
    );
    rt.key(KeyEvent {
        key: Key::Escape,
        mods: Default::default(),
    });
    settle(&mut rt);
    assert!(rt.state.appearance.is_none());
    assert!(rx.try_recv().is_err());
}

#[test]
fn appearance_all_categories_fit_and_reopen_on_selected_group() {
    let (mut s, rx) = fixture();
    s.receive(update(Some("a"), true));
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.5));
    settle(&mut rt);
    press(&mut rt, "edit-appearance");
    press(&mut rt, "appearance-more");
    let mut seen = std::collections::HashSet::new();
    for i in 0..5 {
        press(&mut rt, &format!("appearance-group-{i}"));
        let mut rects: Vec<[f32; 4]> = Vec::new();
        for e in rt.elements() {
            if let Some(key) = e
                .key
                .as_deref()
                .and_then(|key| key.strip_prefix("appearance-icon-"))
            {
                assert!(seen.insert(key.to_string()));
                let [x, y, w, h] = e.rect;
                assert!(
                    w >= 34. && h >= 34. && x >= 0. && y >= 0. && x + w <= 740. && y + h <= 535.,
                    "{key} {:?}",
                    e.rect
                );
                for &[a, b, c, d] in &rects {
                    assert!(
                        a + c <= x || x + w <= a || b + d <= y || y + h <= b,
                        "overlapping {key}"
                    );
                }
                rects.push(e.rect);
            }
        }
        assert_eq!(rects.len(), 24);
    }
    assert_eq!(seen.len(), 120);
    press(&mut rt, "appearance-icon-compass");
    press(&mut rt, "appearance-save");
    assert!(matches!(rx.try_recv(),Ok(Action::Appearance{icon,..}) if icon=="compass"));
    rt.update(|s, _| s.receive(page_with_image("compass")));
    settle(&mut rt);
    press(&mut rt, "edit-appearance");
    assert!(rect(&rt, "appearance-icon-compass").is_some());
    press(&mut rt, "appearance-more");
    press(&mut rt, "appearance-icon-anchor");
    press(&mut rt, "appearance-cancel");
    assert!(rx.try_recv().is_err());
}
pub(super) fn check_uploaded_icon(rt: &Runtime<Desktop>, selected: bool) {
    let elements = rt.elements();
    let button = elements
        .iter()
        .find(|e| e.key.as_deref() == Some("appearance-custom"))
        .unwrap();
    let image = elements
        .iter()
        .find(|e| e.key.as_deref() == Some("appearance-thumbnail"))
        .unwrap();
    assert!(button.border_color.is_none() && image.border_color.is_none());
    assert_eq!(
        button.label.as_deref(),
        Some(if selected {
            "使用这张图片，已选中"
        } else {
            "使用这张图片"
        })
    );
    for axis in 0..2 {
        assert_eq!(button.rect[axis + 2], CONTROL_LARGE);
        assert_eq!(image.rect[axis + 2], CONTROL_SMALL);
        assert!(
            (image.rect[axis] - button.rect[axis] - (CONTROL_LARGE - CONTROL_SMALL) / 2.).abs()
                < 1.
        );
    }
}
fn page_with_image(icon: &str) -> Event {
    let mut page = update(Some("a"), true);
    if let Event::Chat(p, _, _) = &mut page {
        let entry = &mut p.groups[0].sessions[0];
        entry.icon = icon.into();
        entry.appearance_version = Some(1);
    }
    page
}
#[test]
fn appearance_local_preview_cancel_reselect_and_rename() {
    let (mut s, rx) = fixture();
    s.receive(update(Some("a"), true));
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    settle(&mut rt);
    press(&mut rt, "edit-appearance");
    press(&mut rt, "appearance-upload");
    assert!(!rt.file_dialog().unwrap().1.add_to_recent);
    rt.resolve_file_dialog(None).unwrap();
    settle(&mut rt);
    assert!(rx.try_recv().is_err());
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
    assert!(rx.try_recv().is_err());
    check_uploaded_icon(&rt, true);
    press(&mut rt, "appearance-more");
    check_uploaded_icon(&rt, true);
    assert!(rect(&rt, "appearance-upload").is_some());
    press(&mut rt, "appearance-icon-code");
    check_uploaded_icon(&rt, false);
    press(&mut rt, "appearance-more");
    check_uploaded_icon(&rt, false);
    press(&mut rt, "appearance-custom");
    check_uploaded_icon(&rt, true);
    press(&mut rt, "appearance-save");
    let Action::Appearance { icon, .. } = rx.try_recv().unwrap() else {
        panic!()
    };
    assert!(icon.starts_with("rgba36:") && icon.len() == 6919);
    rt.update(|s, _| s.receive(page_with_image(&icon)));
    settle(&mut rt);
    assert!(rt.state.session_images.contains_key(&icon));
    press(&mut rt, "edit-appearance");
    check_uploaded_icon(&rt, true);
    rt.update(|s, _| s.appearance.as_mut().unwrap().name = TextEdit::new("改名"));
    settle(&mut rt);
    press(&mut rt, "appearance-save");
    assert!(
        matches!(rx.try_recv(),Ok(Action::Appearance{icon:k,name,version:1,..}) if k==icon && name=="改名")
    );
    rt.update(|s, _| s.receive(page_with_image("chat")));
    assert!(rt.state.session_images.is_empty());
}
