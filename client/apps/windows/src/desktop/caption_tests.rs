use super::super::caption::Menu;
use rune::{Env, Key, KeyEvent, Runtime};

pub(in crate::desktop) fn settle(rt: &mut Runtime<Desktop>) {
    for _ in 0..120 {
        rt.frame(1. / 60.);
        if !rt.animating() {
            break;
        }
    }
}
pub(in crate::desktop) fn press(rt: &mut Runtime<Desktop>, key: &str) {
    let [x, y, w, h] = rt
        .elements()
        .iter()
        .find(|e| e.key.as_deref() == Some(key))
        .unwrap_or_else(|| panic!("missing {key}"))
        .rect;
    rt.pointer_move(x + w / 2., y + h / 2.);
    rt.pointer_down(x + w / 2., y + h / 2.);
    rt.pointer_up(x + w / 2., y + h / 2.);
    settle(rt);
    assert_eq!(rt.take_titlebar_action(), None, "{key} must not drag");
}
pub(in crate::desktop) fn key(rt: &mut Runtime<Desktop>, key: Key) {
    rt.key(KeyEvent {
        key,
        mods: Default::default(),
    });
    settle(rt);
}
#[test]
fn caption_menus_switch_and_restore_without_touching_the_draft() {
    let (mut s, rx) = fixture();
    s.receive(update(Some("b"), true));
    s.draft = TextEdit::new("保留我的草稿");
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    rt.frame(0.);
    press(&mut rt, "menu-session");
    assert_eq!(rt.state.menu, Some(Menu::Session));
    press(&mut rt, "menu-help");
    assert_eq!(rt.state.menu, Some(Menu::Help));
    key(&mut rt, Key::Left);
    assert_eq!(rt.state.menu, Some(Menu::View));
    press(&mut rt, "menu-rail");
    assert!(rt.state.sidebar_collapsed && rt.state.menu.is_none());
    press(&mut rt, "menu-view");
    key(&mut rt, Key::Escape);
    assert_eq!(rt.state.menu, None);
    press(&mut rt, "menu-session");
    press(&mut rt, "menu-model");
    assert!(rt.state.editor.is_some() && rt.state.menu.is_none());
    key(&mut rt, Key::Escape);
    press(&mut rt, "menu-session");
    press(&mut rt, "menu-new");
    assert!(rt.state.sidebar_collapsed && rt.state.appearance.is_some());
    assert!(
        rt.elements()
            .iter()
            .any(|e| e.key.as_deref() == Some("create-dialog"))
    );
    key(&mut rt, Key::Escape);
    assert!(rt.state.appearance.is_none());
    assert_eq!(rt.state.selected, "b");
    assert_eq!(rt.state.draft.text, "保留我的草稿");
    assert!(rx.try_recv().is_err());
}
#[test]
fn menu_navigation_respects_unsaved_settings_and_dismissal() {
    let (mut s, rx) = fixture();
    s.receive(update(Some("b"), true));
    s.sidebar_collapsed = true;
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    rt.frame(0.);
    press(&mut rt, "menu-view");
    press(&mut rt, "menu-settings");
    assert!(rt.state.settings);
    rt.update(|s, _| s.name = TextEdit::new("新名称"));
    settle(&mut rt);
    press(&mut rt, "menu-view");
    press(&mut rt, "menu-settings");
    assert_eq!(rt.state.departure, Some(Destination::Chat));
    press(&mut rt, "stay");
    assert!(rt.state.dirty());
    press(&mut rt, "menu-session");
    press(&mut rt, "menu-new");
    assert_eq!(
        rt.state.departure,
        Some(Destination::New(
            rt.state.groups[0].create_target().unwrap()
        ))
    );
    assert!(rt.state.sidebar_collapsed && rt.state.appearance.is_none());
    press(&mut rt, "discard");
    assert!(rt.state.sidebar_collapsed && rt.state.appearance.is_some() && !rt.state.settings);
    press(&mut rt, "create-cancel");
    press(&mut rt, "menu-session");
    press(&mut rt, "draft-b");
    assert!(rt.state.menu.is_none());
    assert!(rx.try_recv().is_err());
}

#[test]
fn full_width_caption_uses_the_rail_color_even_when_collapsed() {
    for (width, height) in [(740., 535.), (940., 680.), (1440., 900.)] {
        let (s, _rx) = fixture();
        let mut rt = Runtime::new(s, view, (width, height), Env::new(true, 1.));
        rt.frame(0.);
        let mut original = Vec::new();
        for collapsed in [false, true, false] {
            let elements = rt.elements();
            let find = |key: &str| elements.iter().find(|e| e.key.as_deref() == Some(key));
            let bar = find("caption").unwrap();
            assert_eq!(bar.rect, [0., 0., width, TITLEBAR_HEIGHT]);
            assert_eq!(bar.fill, c(SIDEBAR));
            assert_eq!(find("main-panel").unwrap().rect[1], TITLEBAR_HEIGHT);
            assert_eq!(find("sidebar").is_none(), collapsed);
            if let Some(rail) = find("sidebar") {
                assert_eq!(rail.rect[1], TITLEBAR_HEIGHT);
                assert_eq!(rail.fill, bar.fill);
            }
            let mut positions = Vec::new();
            for key in ["toggle-sidebar", "menu-session", "menu-view", "menu-help"] {
                let item = find(key).unwrap();
                let [_, top, _, h] = item.rect;
                assert_eq!(top + h / 2., TITLEBAR_HEIGHT / 2.);
                assert_eq!(item.fill, bar.fill, "{key}");
                positions.push(item.rect);
            }
            if original.is_empty() {
                original = positions;
            } else {
                assert_eq!(original, positions);
            }
            press(&mut rt, "toggle-sidebar");
            rt.pointer_move(width / 2., TITLEBAR_HEIGHT / 2.);
            settle(&mut rt);
        }
    }
}
