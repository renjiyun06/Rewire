use super::activity_tests::{press, rect, settle};
use rune::{Env, Runtime};

fn assert_no_tip(rt: &Runtime<Desktop>) {
    let elements = rt.elements();
    let handle = elements
        .iter()
        .find(|e| e.key.as_deref() == Some("sidebar-handle"))
        .unwrap();
    assert!(handle.help.is_none());
    assert_eq!(handle.label.as_deref(), Some("调整侧边栏宽度"));
}

pub(super) fn move_split(rt: &mut Runtime<Desktop>, offset: f32, expected: f32) {
    let [x, y, w, h] = rect(rt, "sidebar-handle").unwrap();
    let x = x + w / 2.;
    let y = y + h / 2.;
    rt.pointer_move(x, y);
    rt.frame(1. / 60.);
    assert_eq!(rt.cursor(), rune::Cursor::ResizeEw);
    assert_no_tip(rt);
    rt.pointer_down(x, y);
    rt.pointer_move(x + offset / 2., y);
    rt.frame(1. / 60.);
    rt.pointer_move(x + offset, y);
    rt.frame(1. / 60.);
    assert_eq!(rect(rt, "sidebar").unwrap()[2], expected, "live drag");
    assert_no_tip(rt);
    rt.pointer_up(x + offset, y);
    settle(rt);
    assert_eq!(rect(rt, "sidebar").unwrap()[2], expected, "committed");
    assert_eq!(rect(rt, "main-panel").unwrap()[0], expected);
    assert_eq!(rt.take_titlebar_action(), None);
}

#[test]
fn dragging_resizes_both_ways_keeps_the_draft_and_respects_small_windows() {
    for (width, scale, cap) in [(740., 1., 244.), (940., 1.5, 444.), (1440., 2., 480.)] {
        let (mut s, rx) = fixture();
        s.receive(update(Some("a"), true));
        s.draft = TextEdit::new("当前草稿");
        let mut rt = Runtime::new(s, view, (width, 680.), Env::new(true, scale));
        settle(&mut rt);
        let [x, y, w, h] = rect(&rt, "sidebar-handle").unwrap();
        assert_eq!(
            (x + w / 2., y, h),
            (200., TITLEBAR_HEIGHT, 680. - TITLEBAR_HEIGHT)
        );
        move_split(&mut rt, 35., 235.);
        move_split(&mut rt, 320., cap);
        assert!(rect(&rt, "main-panel").unwrap()[2] >= 496.);
        assert!(rect(&rt, "editor").unwrap()[0] >= cap);
        move_split(&mut rt, 120. - cap, 168.);
        move_split(&mut rt, 50., 218.);
        press(&mut rt, "toggle-sidebar");
        assert!(rect(&rt, "sidebar-handle").is_none());
        assert_eq!(rect(&rt, "main-panel").unwrap()[0], 0.);
        press(&mut rt, "toggle-sidebar");
        assert_eq!(rect(&rt, "sidebar").unwrap()[2], 218.);
        press(&mut rt, "sidebar-handle");
        press(&mut rt, "sidebar-handle");
        assert_eq!(
            rect(&rt, "sidebar").unwrap()[2],
            SIDEBAR_WIDTH,
            "double click resets"
        );
        assert_eq!(rt.state.draft.text, "当前草稿");
        assert_eq!(rt.state.selected, "a");
        assert!(rx.try_recv().is_err());
    }
}

#[test]
fn desktop_remembers_user_width_and_only_temporarily_constrains_it() {
    let folder = std::env::temp_dir().join(format!("rewire-sidebar-{}", uuid::Uuid::new_v4()));
    std::fs::create_dir(&folder).unwrap();
    let file = folder.join("sidebar-width.txt");
    let (mut s, _) = fixture();
    s.receive(update(Some("a"), true));
    s.settings = true;
    s.sidebar_size = sidebar_size::Width::load(&folder);
    let mut rt = Runtime::new(s, view, (940., 680.), Env::new(true, 1.));
    settle(&mut rt);
    move_split(&mut rt, 154., 354.);
    assert_eq!(std::fs::read_to_string(&file).unwrap(), "354");
    let restored = sidebar_size::Width::load(&folder);
    assert_eq!(restored.visible(740.), 244.);
    // At fractional display scales the upper bound must still round-trip as a u16.
    assert_eq!(restored.visible(740.75), 244.);
    assert_eq!(restored.visible(940.), 354.);
    std::fs::write(&file, "NaN").unwrap();
    assert_eq!(sidebar_size::Width::load(&folder).visible(940.), 200.);
    std::fs::remove_file(&file).unwrap();
    std::fs::remove_dir(&folder).unwrap();
}
