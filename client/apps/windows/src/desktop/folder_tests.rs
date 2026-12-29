use super::activity_tests::{press, rect, settle};
use crate::wire::{Change, Edge};
use rune::{Env, Key, KeyEvent, Mods, Runtime};
use std::sync::mpsc::Receiver;

fn grouped(binding: &str, explicit: bool) -> Event {
    let mut event = update(Some("a"), explicit);
    let Event::Chat(page, _, _) = &mut event else {
        unreachable!()
    };
    let remote = &mut page.groups[1];
    let mut other = remote.sessions[0].clone();
    other.main = false;
    other.id = "c".into();
    other.name = "项目汇总".into();
    other.archive_binding = "c-1".into();
    other.pin_binding = "old".into();
    other.pin_order = 1;
    remote.sessions.push(other);
    remote.outline = Some(
        serde_json::from_value(serde_json::json!({
            "binding":binding,"folders":[
                {"id":"p","parent":"","name":"工作"},
                {"id":"q","parent":"p","name":"研发"},
                {"id":"r","parent":"","name":"资料"}],
            "members":{"c":"q"},"orders":{"":["p","b","r"]}
        }))
        .unwrap(),
    );
    event
}

fn start(width: f32, scale: f32) -> (Runtime<Desktop>, Receiver<Action>) {
    let (mut s, rx) = fixture();
    s.receive(grouped("v1", true));
    s.draft = TextEdit::new("尚未发送");
    let mut rt = Runtime::new(s, view, (width, 535.), Env::new(true, scale));
    settle(&mut rt);
    (rt, rx)
}

fn dots(rt: &Runtime<Desktop>, key: &str) -> usize {
    let [x, y, w, h] = rect(rt, key).unwrap();
    rt.elements()
        .iter()
        .filter(|i| {
            let [left, top, width, height] = i.rect;
            width == 3. && height == 3. && (x..x + w).contains(&left) && (y..y + h).contains(&top)
        })
        .count()
}

#[test]
fn only_the_active_row_shows_more_and_only_the_host_offers_status() {
    let (mut rt, _rx) = start(740., 1.);
    assert!(rect(&rt, "host-status").is_none());
    assert_eq!(dots(&rt, "host-more-b"), 0);
    assert_eq!(dots(&rt, "folder-more-p"), 0);
    let [x, y, _, h] = rect(&rt, "host-fold-b").unwrap();
    rt.pointer_move(x + 20., y + h / 2.);
    settle(&mut rt);
    assert_eq!(dots(&rt, "host-more-b"), 3);
    press(&mut rt, "host-more-b");
    rt.pointer_move(1., 1.);
    settle(&mut rt);
    assert_eq!(dots(&rt, "host-more-b"), 3);
    let status = rect(&rt, "host-status").unwrap();
    for key in ["folder-new-session", "folder-new", "project-new"] {
        assert!(rect(&rt, key).unwrap()[1] < status[1]);
    }
    press(&mut rt, "host-status");
    rt.pointer_move(1., 1.);
    settle(&mut rt);
    assert_eq!(dots(&rt, "host-more-b"), 3);
    rt.update(|_, tx| tx.focus("folder-p", true));
    settle(&mut rt);
    assert_eq!(dots(&rt, "folder-more-p"), 3);
    rt.update(|_, tx| tx.focus("folder-q", true));
    settle(&mut rt);
    assert_eq!(dots(&rt, "folder-more-p"), 0);
    assert_eq!(dots(&rt, "folder-more-q"), 3);
    press(&mut rt, "folder-more-q");
    assert!(rect(&rt, "host-status").is_none());
    assert!(rect(&rt, "folder-new").is_some());
}

#[test]
fn folded_groups_show_nested_activity_and_selection_without_totals() {
    let (mut rt, _rx) = start(740., 1.);
    rt.update(|s, _| {
        s.select("c");
        s.groups[1].sessions[1].busy = true;
    });
    settle(&mut rt);
    assert!(rect(&rt, "folder-spinner-p").is_none());
    for key in ["folder-p", "folder-q", "folder-r"] {
        let [x, y, w, h] = rect(&rt, key).unwrap();
        assert!(!rt.elements().iter().any(|e| {
            (x..x + w).contains(&e.rect[0])
                && (y..y + h).contains(&e.rect[1])
                && e.text
                    .as_deref()
                    .is_some_and(|t| t.parse::<usize>().is_ok())
        }));
    }
    press(&mut rt, "folder-p");
    rt.pointer_move(1., 1.);
    settle(&mut rt);
    let spinner = rect(&rt, "folder-spinner-p").unwrap();
    assert!(spinner[0] + spinner[2] < rect(&rt, "folder-more-p").unwrap()[0]);
    assert_eq!(dots(&rt, "folder-more-p"), 3);
    press(&mut rt, "host-fold-b");
    rt.pointer_move(1., 1.);
    settle(&mut rt);
    assert_eq!(dots(&rt, "host-more-b"), 3);
    assert_eq!(rt.state.selected, "c");
}

#[test]
fn nested_order_collapse_and_menu_keep_current_draft() {
    for (w, scale) in [(664., 1.), (740., 1.25), (940., 2.)] {
        let (mut rt, rx) = start(w, scale);
        let y = |key| rect(&rt, key).unwrap()[1];
        assert!(
            y("folder-p") < y("folder-q")
                && y("folder-q") < y("item-c")
                && y("item-c") < y("item-b")
                && y("item-b") < y("folder-r")
        );
        assert!(rect(&rt, "session-pin-c").is_none());
        press(&mut rt, "folder-p");
        assert!(rect(&rt, "folder-q").is_none() && rect(&rt, "item-c").is_none());
        rt.update(|s, tx| s.receive_directory(grouped("v2", false), tx));
        settle(&mut rt);
        assert!(rect(&rt, "item-c").is_none());
        press(&mut rt, "folder-p");
        press(&mut rt, "session-more-c");
        assert!(rect(&rt, "pin-action").is_none() && rect(&rt, "archive-action").is_some());
        press(&mut rt, "move-session");
        press(&mut rt, "destination-");
        press(&mut rt, "folder-save");
        let Action::Organize(request) = rx.try_recv().unwrap() else {
            panic!()
        };
        assert_eq!((&*request.owner, &*request.binding), ("b", "v2"));
        assert!(
            matches!(request.change, Change::GroupSession{session,folder} if session=="c" && folder.is_empty())
        );
        assert_eq!(rt.state.draft.text, "尚未发送");
        assert_eq!(rt.state.selected, "a");
        assert!(rx.try_recv().is_err());
    }
}

#[test]
fn menu_new_group_and_nested_session_use_the_clicked_computer() {
    let (mut rt, rx) = start(740., 1.25);
    press(&mut rt, "host-more-b");
    press(&mut rt, "folder-new");
    press(&mut rt, "folder-name");
    rt.paste(" 项目资料 ");
    settle(&mut rt);
    press(&mut rt, "folder-save");
    assert!(
        matches!(rx.try_recv(),Ok(Action::Organize(r)) if r.owner=="b" &&
        matches!(&r.change,Change::CreateGroup{parent,name} if parent.is_empty() && name=="项目资料"))
    );
    rt.update(|s, tx| s.receive_directory(grouped("v2", true), tx));
    settle(&mut rt);
    press(&mut rt, "folder-more-q");
    press(&mut rt, "folder-new-session");
    assert!(
        rt.elements()
            .iter()
            .any(|e| e.text.as_deref().is_some_and(|t| t.contains("工作 / 研发")))
    );
    press(&mut rt, "create");
    let Action::CreateSession { target, .. } = rx.try_recv().unwrap() else {
        panic!()
    };
    assert_eq!(target.remote_binding.as_deref(), Some("remote-b"));
    let f = target.folder.unwrap();
    assert_eq!((f.id.as_str(), f.binding.as_str()), ("q", "v2"));
    assert_eq!(rt.state.draft.text, "尚未发送");
}

#[test]
fn stale_dialog_subtrees_cycles_and_dissolution() {
    let (mut rt, rx) = start(664., 1.5);
    press(&mut rt, "folder-more-p");
    press(&mut rt, "folder-move");
    assert!(rect(&rt, "destination-p").is_none() && rect(&rt, "destination-q").is_none());
    press(&mut rt, "destination-r");
    rt.update(|s, tx| s.receive_directory(grouped("v2", false), tx));
    settle(&mut rt);
    assert!(rect(&rt, "folder-problem").is_some());
    press(&mut rt, "folder-save");
    assert!(rx.try_recv().is_err());
    press(&mut rt, "folder-cancel");
    press(&mut rt, "folder-more-q");
    press(&mut rt, "folder-dissolve");
    assert!(rx.try_recv().is_err());
    press(&mut rt, "folder-save");
    assert!(
        matches!(rx.try_recv(),Ok(Action::Organize(r)) if matches!(&r.change,Change::DissolveGroup{folder} if folder=="q"))
    );
}

#[test]
fn keyboard_orders_the_main_session_relative_to_a_folder() {
    let (mut rt, rx) = start(740., 1.);
    rt.update(|_, tx| tx.focus("item-b", true));
    settle(&mut rt);
    rt.key(KeyEvent {
        key: Key::Up,
        mods: Mods::ALT,
    });
    settle(&mut rt);
    let Action::Organize(r) = rx.try_recv().unwrap() else {
        panic!()
    };
    assert_eq!(
        r.change,
        Change::OrderRow {
            item: "b".into(),
            parent: String::new(),
            anchor: "p".into(),
            edge: Edge::Before
        }
    );
}

fn drag(rt: &mut Runtime<Desktop>, from: &str, to: &str, position: f32, marker: Option<&str>) {
    let [x, y, _, h] = rect(rt, from).unwrap();
    let [dx, dy, _, dh] = rect(rt, to).unwrap();
    let (x, y, dx, dy) = (x + 44., y + 0.5 * h, dx + 45., dy + dh * position);
    rt.pointer_move(x, y);
    rt.pointer_down(x, y);
    rt.pointer_move(x + 10., y + 1.);
    settle(rt);
    rt.pointer_move(dx, dy);
    settle(rt);
    if let Some(k) = marker {
        assert!(rect(rt, k).is_some(), "no insertion marker {k}")
    }
    rt.pointer_up(dx, dy);
    settle(rt);
    assert!(
        !rt.elements()
            .iter()
            .any(|e| e.key.as_deref().is_some_and(|k| k.starts_with("insert-")))
    );
}

#[test]
fn drag_orders_relative_to_a_session_or_folder_and_moves_to_root() {
    for (from, to, y, key, item, parent, anchor, edge) in [
        (
            "item-b",
            "folder-p",
            0.1,
            "insert-p",
            "b",
            "",
            "p",
            Edge::Before,
        ),
        (
            "folder-q",
            "item-b",
            0.85,
            "insert-b",
            "q",
            "",
            "b",
            Edge::After,
        ),
        (
            "item-c",
            "folder-r",
            0.5,
            "insert-r",
            "c",
            "r",
            "",
            Edge::Inside,
        ),
        (
            "item-c",
            "agent-b",
            0.5,
            "insert-host-b",
            "c",
            "",
            "",
            Edge::Inside,
        ),
    ] {
        let (mut rt, rx) = start(740., 1.25);
        drag(&mut rt, from, to, y, Some(key));
        let Action::Organize(r) = rx.try_recv().unwrap() else {
            panic!()
        };
        assert_eq!(
            r.change,
            Change::OrderRow {
                item: item.into(),
                parent: parent.into(),
                anchor: anchor.into(),
                edge
            }
        );
        assert_eq!(rt.state.selected, "a");
        assert!(rx.try_recv().is_err());
    }
}

#[test]
fn project_row_is_a_fixed_drop_target_for_sessions_and_whole_branches() {
    for (from, item, fraction) in [("item-b", "b", 0.1), ("folder-p", "p", 0.85)] {
        let (mut rt, rx) = start(740., 1.25);
        rt.update(|s, _| {
            let o = s.groups[1].outline.as_mut().unwrap();
            o.project_groups = true;
            o.folders.iter_mut().find(|f| f.id == "r").unwrap().project = true;
        });
        settle(&mut rt);
        drag(&mut rt, from, "folder-r", fraction, Some("insert-r"));
        let Action::Organize(r) = rx.try_recv().unwrap() else {
            panic!()
        };
        assert_eq!(
            r.change,
            Change::OrderRow {
                item: item.into(),
                parent: "r".into(),
                anchor: "".into(),
                edge: Edge::Inside
            }
        );
        let mut invalid = r.clone();
        for change in [
            Change::MoveGroup {
                folder: "r".into(),
                parent: "p".into(),
            },
            Change::DissolveGroup { folder: "r".into() },
            Change::RenameGroup {
                folder: "r".into(),
                name: "改名".into(),
            },
            Change::OrderRow {
                item: "p".into(),
                parent: "".into(),
                anchor: "r".into(),
                edge: Edge::Before,
            },
        ] {
            invalid.change = change;
            assert!(invalid.check(&rt.state.groups).is_err());
        }
        assert_eq!(rt.state.draft.text, "尚未发送");
    }
}

#[test]
fn foreign_cycle_and_outside_drops_do_nothing() {
    let (mut rt, rx) = start(740., 1.25);
    drag(&mut rt, "folder-p", "folder-q", 0.5, None);
    drag(&mut rt, "item-b", "item-a", 0.5, None);
    drag(&mut rt, "item-c", "settings", 0.5, None);
    assert!(rx.try_recv().is_err());
    assert_eq!(rt.state.draft.text, "尚未发送");
}

#[test]
fn saved_folds_are_local_and_reply_clicks_respect_the_group_dialog() {
    let dir = std::env::temp_dir().join(format!("rewire-folds-{}", uuid::Uuid::new_v4()));
    std::fs::create_dir(&dir).unwrap();
    let (mut rt, rx) = start(740., 1.25);
    rt.update(|s, _| s.folders = folders::State::load(&dir));
    press(&mut rt, "folder-p");
    let restored = folders::State::load(&dir);
    assert!(restored.folded.contains("p"));
    assert!(rx.try_recv().is_err());
    rt.update(|s, _| s.folders = restored);
    press(&mut rt, "host-more-b");
    press(&mut rt, "folder-new");
    rt.update(|s, tx| s.open_reply("c", tx));
    settle(&mut rt);
    assert_eq!(rt.state.selected, "a");
    assert!(rect(&rt, "folder-dialog").is_some() && rx.try_recv().is_err());
    press(&mut rt, "folder-cancel");
    rt.update(|s, tx| s.open_reply("c", tx));
    settle(&mut rt);
    assert!(rect(&rt, "item-c").is_some());
    assert!(matches!(rx.try_recv(),Ok(Action::Open(id)) if id=="c"));
    assert!(!folders::State::load(&dir).folded.contains("p"));
    std::fs::remove_dir_all(dir).unwrap();
}

#[test]
fn drop_into_collapsed_folder_reveals_it_on_receipt_only() {
    let (mut rt, rx) = start(740., 1.);
    press(&mut rt, "folder-p");
    drag(&mut rt, "item-b", "folder-p", 0.5, Some("insert-p"));
    assert!(matches!(rx.try_recv(), Ok(Action::Organize(_))));
    assert!(rt.state.folders.folded.contains("p"));
    let mut receipt = grouped("v2", true);
    if let Event::Chat(p, _, _) = &mut receipt {
        p.groups[1]
            .outline
            .as_mut()
            .unwrap()
            .members
            .insert("b".into(), "p".into());
    }
    rt.update(|s, tx| s.receive_directory(receipt, tx));
    settle(&mut rt);
    assert!(rect(&rt, "item-b").is_some() && rect(&rt, "folder-q").is_some());
    assert_eq!(rt.state.selected, "a");
    assert_eq!(rt.state.draft.text, "尚未发送");
}
