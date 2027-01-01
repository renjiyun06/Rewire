use super::activity_tests::{press, rect, settle};
use rune::{Env, Runtime};

fn page(selected: &str, archived: bool, explicit: bool) -> Event {
    let mut event = update(Some(selected), explicit);
    let Event::Chat(p, _, _) = &mut event else {
        unreachable!()
    };
    let g = &mut p.groups[1];
    let mut t = g.sessions[0].clone();
    t.main = false;
    t.id = "c".into();
    t.name = "会话 02".into();
    t.archive_binding = if archived { "c/2/0" } else { "c/1/0" }.into();
    if archived {
        t.archived_at = Some(3);
        g.archived_sessions.push(t);
    } else {
        g.sessions.push(t);
    }
    event
}

#[test]
fn footer_stays_fixed_while_switching_directories_settings_and_connection() {
    for (width, scale) in [(664., 1.), (740., 1.5), (1100., 2.)] {
        let (mut s, rx) = fixture();
        s.receive(page("a", true, true));
        s.draft = TextEdit::new("保留草稿");
        let mut rt = Runtime::new(s, view, (width, 536.), Env::new(true, scale));
        settle(&mut rt);
        let gear = rect(&rt, "settings").unwrap();
        let open = rect(&rt, "archive-open").unwrap();
        assert_eq!(gear[1], open[1]);
        assert_eq!(&gear[2..], &[32., 32.]);
        assert!(
            open[0] + open[2] <= gear[0] && gear[0] + gear[2] <= rect(&rt, "sidebar").unwrap()[2]
        );
        assert!(rect(&rt, "local-status").is_none());
        press(&mut rt, "archive-open");
        assert_eq!(rect(&rt, "settings"), Some(gear));
        assert!(rect(&rt, "item-c").is_some() && rect(&rt, "item-a").is_none());
        assert!(rect(&rt, "host-more-a").is_none() && rect(&rt, "host-more-b").is_none());
        press(&mut rt, "settings");
        assert!(rt.state.settings);
        press(&mut rt, "archive-back");
        assert!(rt.state.settings && rect(&rt, "item-a").is_some());
        rt.update(|s, _| s.receive(Event::Status(State::Offline, "断开".into())));
        settle(&mut rt);
        assert_eq!(rect(&rt, "settings"), Some(gear));
        assert!(rect(&rt, "local-status").unwrap()[1] < gear[1]);
        press(&mut rt, "toggle-sidebar");
        press(&mut rt, "menu-view");
        press(&mut rt, "menu-archive");
        assert!(rt.state.archive.showing && !rt.state.sidebar_collapsed);
        assert_eq!(rt.state.draft.text, "保留草稿");
        assert_eq!(rt.state.selected, "a");
        assert!(rx.try_recv().is_err());
    }
}

#[test]
fn spinner_stays_in_its_column_when_the_menu_is_revealed() {
    for (width, scale) in [(664., 1.), (740., 1.25), (940., 1.5)] {
        let selected = "a";
        let (mut s, rx) = fixture();
        s.receive(page(selected, false, true));
        let sessions = &mut s.groups[1].sessions;
        sessions[0].busy = true;
        sessions[0].pin_binding = "b/p0".into();
        sessions[1].pending = true;
        sessions[1].name = "需要在侧栏里截断的很长的会话名称".into();
        let mut rt = Runtime::new(s, view, (width, 535.), Env::new(true, scale));
        settle(&mut rt);
        let main = rect(&rt, "session-spinner-b").unwrap();
        let idle = rect(&rt, "session-spinner-c").unwrap();
        assert_eq!(idle[0], main[0], "spinner alignment at {scale}x");
        let [x, y, _, h] = rect(&rt, "item-c").unwrap();
        rt.pointer_move(x + 40., y + h / 2.);
        settle(&mut rt);
        let shifted = rect(&rt, "session-spinner-c").unwrap();
        let [left, top, w, h] = rect(&rt, "session-more-c").unwrap();
        assert_eq!(shifted, idle);
        assert!(shifted[0] + shifted[2] < left);
        assert_eq!(rect(&rt, "session-spinner-b"), Some(main));
        rt.pointer_move(left + w / 2., top + h / 2.);
        settle(&mut rt);
        assert_eq!(rect(&rt, "session-spinner-c"), Some(shifted));
        rt.pointer_move(main[0], main[1]);
        settle(&mut rt);
        assert_eq!(rect(&rt, "session-spinner-c"), Some(idle));
        assert_eq!(rect(&rt, "session-spinner-b").unwrap()[0], shifted[0]);
        // Tab from a pointer-focused row must reveal its adjacent action.
        rt.update(|_, tx| tx.focus("item-c", false));
        settle(&mut rt);
        assert_eq!(rect(&rt, "session-spinner-c"), Some(idle));
        super::caption_tests::key(&mut rt, rune::Key::Tab);
        assert!(
            rt.elements()
                .iter()
                .any(|e| { e.key.as_deref() == Some("session-more-c") && e.focused })
        );
        assert_eq!(rect(&rt, "session-spinner-c"), Some(shifted));
        rt.update(|_, tx| tx.focus("item-b", true));
        settle(&mut rt);
        assert_eq!(rect(&rt, "session-spinner-c"), Some(idle));
        press(&mut rt, "session-more-c");
        rt.pointer_move(main[0], main[1]);
        settle(&mut rt);
        assert!(rect(&rt, "archive-menu").is_some());
        assert_eq!(rect(&rt, "session-spinner-c"), Some(shifted));
        assert_eq!(rt.state.selected, selected);
        assert!(rx.try_recv().is_err());
    }
}

#[test]
fn selected_session_reserves_room_for_more_without_hover() {
    for (selected, other) in [("b", "c"), ("c", "b")] {
        let (mut s, _rx) = fixture();
        s.receive(page(selected, false, true));
        for row in &mut s.groups[1].sessions {
            row.busy = true;
            row.pin_binding = format!("{}/p0", row.id);
        }
        let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
        settle(&mut rt);
        let [x, _, w, _] = rect(&rt, &format!("session-spinner-{selected}")).unwrap();
        let [left, ..] = rect(&rt, &format!("session-more-{selected}")).unwrap();
        assert!(x + w < left);
        assert_eq!(
            rect(&rt, &format!("session-spinner-{other}")).unwrap()[0],
            x
        );
    }
}

#[test]
fn main_menu_can_only_pin_and_unpin_even_while_busy() {
    let snapshot = |version: u64, explicit: bool| {
        let mut event = page("a", false, explicit);
        let Event::Chat(p, _, _) = &mut event else {
            unreachable!()
        };
        for group in &mut p.groups {
            let main = &mut group.sessions[0];
            main.archive_binding = format!("{}/a0", main.id);
            main.pin_binding = format!("{}/p{version}", main.id);
        }
        let rows = &mut p.groups[1].sessions;
        rows[0].busy = true;
        rows[0].pin_order = if version == 1 { 2 } else { 0 };
        rows[1].pin_order = 1;
        rows[1].pin_binding = "c/p1".into();
        event
    };
    let (mut s, rx) = fixture();
    s.receive(snapshot(0, true));
    s.draft = TextEdit::new("当前对话的草稿");
    let mut rt = Runtime::new(s, view, (664., 535.), Env::new(true, 1.5));
    settle(&mut rt);
    let y = |rt: &Runtime<Desktop>, id: &str| rect(rt, &format!("item-{id}")).unwrap()[1];
    assert!(y(&rt, "c") < y(&rt, "b"));
    for (version, pin) in [(1, true), (2, false)] {
        press(&mut rt, "session-more-b");
        assert!(rect(&rt, "pin-action").is_some() && rect(&rt, "archive-action").is_none());
        let menu = rt.state.archive.menu.as_ref().unwrap();
        assert!(menu.archive.is_none() && menu.pin.as_ref().unwrap().pin == pin);
        press(&mut rt, "pin-action");
        assert!(
            matches!(rx.try_recv(), Ok(Action::Pin(r)) if r.id=="b" && r.pin==pin && r.binding==format!("b/p{}", version-1))
        );
        rt.update(|s, tx| s.receive_directory(snapshot(version, true), tx));
        settle(&mut rt);
        assert!(rt.state.archive.menu.is_none());
        assert_eq!(rect(&rt, "session-pin-b").is_some(), pin);
        assert_eq!(y(&rt, "b") < y(&rt, "c"), pin);
        assert!(y(&rt, "a") < y(&rt, "b") && y(&rt, "a") < y(&rt, "c"));
        assert_eq!(rt.state.selected, "a");
        assert_eq!(rt.state.draft.text, "当前对话的草稿");
    }
    press(&mut rt, "session-more-a");
    assert!(rect(&rt, "pin-action").is_some() && rect(&rt, "archive-action").is_none());
    rt.update(|s, tx| s.receive_directory(snapshot(3, false), tx));
    settle(&mut rt);
    assert!(rt.state.archive.menu.is_none() && rx.try_recv().is_err());
}

#[test]
fn row_menu_moves_only_its_target_and_wont_follow_a_changed_binding() {
    let (mut s, rx) = fixture();
    s.receive(page("a", false, true));
    s.draft = TextEdit::new("本机草稿");
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.25));
    settle(&mut rt);
    assert!(rect(&rt, "session-more-a").is_none());
    assert!(rect(&rt, "session-more-b").is_none());
    press(&mut rt, "session-more-c");
    let request = rt.state.archive.menu.clone().unwrap().archive.unwrap();
    assert!(rect(&rt, "pin-action").is_none()); // older server
    press(&mut rt, "archive-action");
    assert!(
        matches!(rx.try_recv(),Ok(Action::Archive(r)) if r == request && r.id=="c" && r.archive)
    );
    rt.update(|s, _| s.receive(page("a", true, true)));
    settle(&mut rt);
    assert!(rect(&rt, "item-c").is_none());
    assert_eq!(rt.state.selected, "a");
    assert_eq!(rt.state.draft.text, "本机草稿");
    press(&mut rt, "archive-open");
    press(&mut rt, "session-more-c");
    rt.update(|s, _| s.receive(page("a", false, false)));
    settle(&mut rt);
    assert!(rt.state.archive.menu.is_none());
    assert!(rect(&rt, "archive-empty").is_some());
    rt.update(|s, _| {
        s.groups[1].sessions[1].waiting = 1;
        s.move_session(request.clone());
        assert!(s.archive.issue.is_some());
        s.groups[1].sessions[1].waiting = 0;
        s.groups[1].sessions[1].archive_binding = "new".into();
        s.move_session(request.clone());
        assert!(s.archive.issue.is_some());
    });
    assert!(rx.try_recv().is_err());
}

#[test]
fn pin_busy_row_keeps_selection_draft_and_order_within_its_host() {
    let snapshot = |rank: u64, explicit: bool| {
        let mut event = page("a", false, explicit);
        let Event::Chat(p, _, _) = &mut event else {
            unreachable!()
        };
        let rows = &mut p.groups[1].sessions;
        rows[1].pin_binding = format!("c/p{rank}");
        rows[1].pin_order = rank;
        rows[1].busy = true;
        rows[1].name = "需要在窄侧栏中截断的名称".into();
        let mut other = rows[1].clone();
        other.id = "d".into();
        other.pin_binding = "d/p1".into();
        other.pin_order = 1;
        rows.push(other);
        event
    };
    let (mut s, rx) = fixture();
    s.receive(snapshot(0, true));
    s.draft = TextEdit::new("保留本机草稿");
    let mut rt = Runtime::new(s, view, (664., 535.), Env::new(true, 1.5));
    settle(&mut rt);
    let y = |rt: &Runtime<Desktop>, id: &str| rect(rt, &format!("item-{id}")).unwrap()[1];
    assert!(y(&rt, "a") < y(&rt, "d") && y(&rt, "d") < y(&rt, "b") && y(&rt, "b") < y(&rt, "c"));
    press(&mut rt, "session-more-c");
    assert!(rect(&rt, "pin-action").unwrap()[1] < rect(&rt, "archive-action").unwrap()[1]);
    press(&mut rt, "pin-action");
    assert!(matches!(rx.try_recv(), Ok(Action::Pin(r)) if r.id=="c" && r.pin && r.binding=="c/p0"));
    rt.update(|s, tx| s.receive_directory(snapshot(2, true), tx));
    settle(&mut rt);
    assert!(y(&rt, "a") < y(&rt, "c") && y(&rt, "c") < y(&rt, "d") && y(&rt, "d") < y(&rt, "b"));
    assert_eq!(rt.state.groups[1].sessions[0].id, "b");
    assert!(!rt.state.working && rt.state.archive.pending_pin.is_none());
    press(&mut rt, "session-more-c");
    let pin = rect(&rt, "session-pin-c").unwrap();
    let spin = rect(&rt, "session-spinner-c").unwrap();
    let dots = rect(&rt, "session-more-c").unwrap();
    assert!(pin[0] + pin[2] < spin[0] && spin[0] + spin[2] < dots[0]);
    let stale = rt.state.archive.menu.clone().unwrap().pin.unwrap();
    assert!(!stale.pin);
    rt.update(|s, tx| s.receive_directory(snapshot(0, false), tx));
    settle(&mut rt);
    assert!(rect(&rt, "session-pin-c").is_none() && rt.state.archive.menu.is_none());
    assert!(y(&rt, "b") < y(&rt, "c"));
    rt.state.pin_session(stale);
    assert!(rt.state.archive.issue.is_some() && rx.try_recv().is_err());
    assert_eq!(rt.state.selected, "a");
    assert_eq!(rt.state.draft.text, "保留本机草稿");
}

#[test]
fn a_local_pin_and_unpin_reveal_the_moved_row_in_a_long_list() {
    let snapshot = |rank: u64| {
        let mut event = page("a", false, true);
        let Event::Chat(p, _, _) = &mut event else {
            unreachable!()
        };
        let rows = &mut p.groups[1].sessions;
        let mut last = rows.pop().unwrap();
        for i in 0..24 {
            let mut row = last.clone();
            row.id = format!("row-{i}");
            rows.push(row);
        }
        last.pin_binding = format!("c/p{rank}");
        last.pin_order = rank;
        rows.push(last);
        event
    };
    let (mut s, rx) = fixture();
    s.receive(snapshot(1));
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.25));
    settle(&mut rt);
    for pin in [false, true] {
        press(&mut rt, "session-more-c");
        press(&mut rt, "pin-action");
        assert!(matches!(rx.try_recv(), Ok(Action::Pin(r)) if r.id=="c" && r.pin==pin));
        rt.update(|s, tx| s.receive_directory(snapshot(if pin { 2 } else { 0 }), tx));
        settle(&mut rt);
        let row = rect(&rt, "item-c").unwrap();
        let list = rect(&rt, "list").unwrap();
        assert!(
            row[1] >= list[1] - 1. && row[1] + row[3] <= list[1] + list[3] + 1.,
            "pin={pin} {row:?} {list:?}"
        );
        assert_eq!(rt.state.selected, "a");
    }
}

#[test]
fn archived_chat_is_read_only_and_restoring_keeps_the_unsent_draft() {
    let (mut s, rx) = fixture();
    s.receive(page("c", false, true));
    s.draft = TextEdit::new("尚未发送");
    assert!(s.can_send());
    s.receive(page("c", true, false)); // moved on the web during this selection
    assert!(!s.can_send() && !context_ui::available(&s) && !session_editor::available(&s));
    s.send();
    assert!(rx.try_recv().is_err());
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.5));
    settle(&mut rt);
    assert!(rect(&rt, "editor").is_none() && rect(&rt, "edit-appearance").is_none());
    assert!(rect(&rt, "header-archive").is_some() && rect(&rt, "turns-c").is_some());
    press(&mut rt, "archive-open");
    press(&mut rt, "archive-restore");
    assert!(
        matches!(rx.try_recv(),Ok(Action::Archive(r)) if !r.archive && r.id=="c" && r.binding=="c/2/0")
    );
    rt.update(|s, _| s.receive(page("c", false, true)));
    settle(&mut rt);
    assert!(rect(&rt, "draft-c").is_some() && rect(&rt, "item-c").is_some());
    assert_eq!(rt.state.draft.text, "尚未发送");
    assert!(rt.state.can_send());
    assert!(rx.try_recv().is_err());
}
