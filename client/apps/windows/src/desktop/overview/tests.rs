use super::*;
use crate::account::{Command, Identity, chats::Overview};
use crate::desktop::tests::{
    caption_tests::{key, press, settle},
    fixture, update,
};
use rune::{Env, Key, Runtime};
use std::sync::mpsc::{Receiver, channel};

fn result(id: &str, failed: bool) -> ResultNote {
    ResultNote {
        id: id.to_owned(),
        at: 100,
        failed,
    }
}
fn rect(rt: &Runtime<Desktop>, key: &str) -> Option<[f32; 4]> {
    rt.elements()
        .iter()
        .find(|e| e.key.as_deref() == Some(key))
        .map(|e| e.rect)
}
fn start() -> (Runtime<Desktop>, Receiver<Command>, Receiver<Action>) {
    let (mut s, rx) = fixture();
    s.receive(update(Some("a"), true));
    s.draft = TextEdit::new("保留这份草稿");
    let g = &mut s.groups[1];
    g.outline = Some(
        serde_json::from_value(serde_json::json!({
            "binding":"server","projectGroups":true,"folders":[
              {"id":"p","parent":"","name":"Rewire","project":true},
              {"id":"w","parent":"p","name":"Windows 客户端"},
              {"id":"r","parent":"w","name":"发布"}],
            "members":{"b":"r"}
        }))
        .unwrap(),
    );
    g.sessions[0].busy = true;
    g.sessions[0].waiting = 1;
    s.folders.folded.insert("p".into());
    let (sender, commands) = channel();
    s.login.sender = Some(sender);
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    rt.update(|s, tx| {
        login::receive(
            s,
            tx,
            0,
            Ok(Identity {
                name: "alice".into(),
                owner: true,
            }),
        );
        s.overview.unread.insert(
            "b".into(),
            vec![result("call-b", false), result("newer", false)],
        );
        s.overview.uncertain.insert("a".into(), "request-a".into());
    });
    settle(&mut rt);
    (rt, commands, rx)
}

#[test]
fn summary_is_by_session_and_carries_each_flag_through_folded_branches() {
    let (mut rt, _, _) = start();
    let g = &rt.state.groups[1];
    let summary = Summary::new(&rt.state);
    assert_eq!(summary.counts, [1, 1, 1]);
    assert_eq!(summary.session("b"), summary.folder("b", "p"));
    assert_eq!(summary.session("b"), summary.host("b"));
    assert!(rect(&rt, "folder-p-unread").is_some());
    assert!(rect(&rt, "folder-spinner-p").is_some());
    assert!(rect(&rt, "session-a-attention").is_some());
    let (_, full) = path(&rt.state.groups, g, &g.sessions[0]);
    assert_eq!(full, "远端B / Rewire / Windows 客户端 / 发布");
    press(&mut rt, "host-fold-b");
    assert!(rect(&rt, "host-b-unread").is_some() && rect(&rt, "host-spinner-b").is_some());
    press(&mut rt, "toggle-sidebar");
    assert!(rect(&rt, "overview-collapsed-mark").is_some());
}

#[test]
fn folded_statuses_stay_aligned_with_the_session_action_column() {
    let (mut rt, _, _) = start();
    let x = rect(&rt, "folder-spinner-p").unwrap()[0];
    press(&mut rt, "host-fold-b");
    for (spin, more) in [("host-spinner-b", "host-more-b")] {
        let label = rect(&rt, spin).unwrap();
        let actions = rect(&rt, more).unwrap();
        assert!(
            (label[0] - x).abs() < 1. && (actions[0] - label[0] - label[2] - SPACE_XS).abs() < 1.,
            "{label:?}, {actions:?}, {x}"
        );
        rt.pointer_move(actions[0] + 5., actions[1] + 5.);
        settle(&mut rt);
        assert_eq!(rect(&rt, spin), Some(label));
    }
    press(&mut rt, "host-fold-b");
    rt.update(|s, _| s.folders.folded.clear());
    settle(&mut rt);
    let session = rect(&rt, "session-spinner-b").unwrap();
    assert!((session[0] - x).abs() < 1., "{session:?}, {x}");
}

#[test]
fn click_only_popup_jumps_to_first_result_without_moving_the_tree_or_losing_drafts() {
    let (mut rt, _commands, rx) = start();
    let [x, y, w, h] = rect(&rt, "overview").unwrap();
    rt.pointer_move(x + w / 2., y + h / 2.);
    settle(&mut rt);
    assert!(rect(&rt, "overview-panel").is_none());
    press(&mut rt, "overview");
    let [x, y, w, h] = rect(&rt, "overview-panel").unwrap();
    assert!(
        x >= 190. && x + w <= 740. && y >= 0. && y + h <= 535.,
        "{x} {y} {w} {h}"
    );
    for group in ["attention", "unread", "active"] {
        assert!(rect(&rt, &format!("overview-head-{group}")).is_some())
    }
    rt.pointer_move(710., 512.);
    settle(&mut rt);
    assert!(rect(&rt, "overview-panel").is_some());
    key(&mut rt, Key::Escape);
    assert!(rect(&rt, "overview-panel").is_none());
    press(&mut rt, "overview");
    rt.pointer_down(710., 512.);
    rt.pointer_up(710., 512.);
    settle(&mut rt);
    assert!(rect(&rt, "overview-panel").is_none());
    press(&mut rt, "overview");
    press(&mut rt, "overview-unread-b");
    assert_eq!(rt.state.selected, "b");
    assert_eq!(rt.state.overview.jump.as_deref(), Some("call-b"));
    assert!(rt.state.folders.folded.contains("p"));
    assert_eq!(rt.state.drafts["a"].edit.text, "保留这份草稿");
    assert!(
        rx.try_iter()
            .any(|a| matches!(a,Action::Open(id) if id=="b"))
    );
    rt.update(|s, tx| {
        s.receive(update(Some("b"), true));
        reveal(s, tx);
    });
    settle(&mut rt);
    assert_eq!(rt.state.overview.jump, None);
    assert!(rt.state.overview.visible.contains("call-b"));
    assert!(!rt.state.overview.visible.contains("call-a"));
}

#[test]
fn receipt_requires_foreground_visible_reply_and_a_matching_login() {
    let (mut rt, commands, _) = start();
    rt.update(|s, _| {
        s.overview.unread.insert(
            "a".into(),
            vec![result("call-a", false), result("offscreen", true)],
        );
    });
    settle(&mut rt);
    assert!(rt.state.overview.visible.contains("call-a"));
    focus(&rt.state, false);
    assert!(acknowledgements(&rt.state).is_empty());
    focus(&rt.state, true);
    assert_eq!(acknowledgements(&rt.state), vec!["call-a"]);
    press(&mut rt, "overview");
    assert!(acknowledgements(&rt.state).is_empty());
    rt.update(|s, tx| poll(s, 10., tx));
    let Command::Chat(attempt, query @ Query::Overview { .. }) = commands.try_recv().unwrap()
    else {
        panic!()
    };
    assert!(
        matches!(&query,Query::Overview{check,seen} if seen.is_empty() && check==&[("a".to_owned(),"request-a".to_owned())])
    );
    rt.update(move |s, tx| {
        let mut data = Overview::default();
        data.confirmed.push("request-a".into());
        data.unread
            .insert("a".into(), vec![result("offscreen", true)]);
        direct::receive(s, tx, attempt, query.clone(), Ok(Reply::Overview(data)));
        assert!(s.overview.uncertain.is_empty());
        assert_eq!(s.overview.notes("a").len(), 1);
        login::logout(s);
        direct::receive(
            s,
            tx,
            attempt,
            query,
            Ok(Reply::Overview(Overview::default())),
        );
    });
    assert!(!rt.state.overview.has_updates());
    assert!(!rt.state.overview.open);
}

#[test]
fn transport_loss_is_neither_completion_nor_a_resend() {
    let (mut s, rx) = fixture();
    s.receive(update(Some("a"), true));
    s.draft = TextEdit::new("只发一次");
    s.send();
    let id = s.sent["a"].message.request.clone();
    s.receive(Event::SyncError("等待确认超时".into(), true));
    assert_eq!(s.overview.uncertain["a"], id);
    let mut page = update(Some("a"), false);
    let Event::Chat(p, _, _) = &mut page else {
        unreachable!()
    };
    p.view.as_mut().unwrap().turns.as_mut().unwrap()[0].request = Some(id);
    s.receive(page);
    assert!(s.overview.uncertain.is_empty());
    s.groups[1].sessions[0].busy = true;
    s.receive(Event::SyncError("网络中断".into(), false));
    assert!(!Summary::new(&s).session("b").active);
    assert_eq!(Summary::new(&s).session("b").issue, Some("断线前处理中"));
    s.receive(update(Some("a"), false));
    assert_eq!(Summary::new(&s).counts, [0; 3]);
    assert_eq!(rx.try_iter().count(), 1);
}

#[test]
fn one_overview_button_opens_at_the_top_from_every_count_and_the_keyboard() {
    let (mut rt, _, _) = start();
    let elements = rt.elements();
    let bar = elements
        .iter()
        .find(|e| e.key.as_deref() == Some("overview"))
        .unwrap();
    assert!(bar.focusable && bar.role == "button");
    assert_eq!(
        bar.label.as_deref(),
        Some("会话概览，进行中 1，待看 1，需关注 1")
    );
    assert!(
        !elements
            .iter()
            .any(|e| e.path.contains("overview/") && e.focusable)
    );
    rt.update(|s, _| {
        let g = &mut s.groups[0];
        for i in 0..14 {
            let mut t = g.sessions[0].clone();
            t.main = false;
            t.id = format!("extra-{i}");
            t.name = format!("会话 {i}");
            s.overview
                .unread
                .insert(t.id.clone(), vec![result(&format!("reply-{i}"), false)]);
            g.sessions.push(t);
        }
    });
    settle(&mut rt);
    for kind in ["active", "unread", "attention"] {
        press(&mut rt, &format!("overview-count-{kind}"));
        let [_, y, _, h] = rect(&rt, "overview-list").unwrap();
        let [_, top, _, height] = rect(&rt, "overview-head-attention").unwrap();
        assert!(top >= y - 1. && top + height <= y + h + 1.);
        rt.update(|_, tx| tx.scroll_to_bottom_instant("overview-list"));
        settle(&mut rt);
        assert!(rect(&rt, "overview-head-attention").unwrap()[1] < y);
        press(&mut rt, "overview");
        assert!(!rt.state.overview.open);
    }
    rt.update(|_, tx| tx.focus("overview", true));
    settle(&mut rt);
    key(&mut rt, Key::Enter);
    assert!(rt.state.overview.open);
    key(&mut rt, Key::Escape);
    assert!(
        rt.elements()
            .iter()
            .any(|e| e.key.as_deref() == Some("overview") && e.focused)
    );
}

#[cfg(feature = "ui-preview")]
#[test]
#[ignore = "Render a local UI fixture without credentials or node access"]
fn preview_overview() {
    let (mut rt, _, _) = start();
    rt.state.groups[0].sessions[0].name = "接口联调".into();
    rt.state.groups[1].sessions[0].name = "安装包验证".into();
    rt.state.groups[0].agent = "开发机".into();
    rt.state.groups[1].agent = "办公室".into();
    rt.state.overview.unread.get_mut("b").unwrap()[0].at = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .unwrap()
        .as_secs() as i64;
    rt.state.overview.open = true;
    rt.state.turns.clear();
    let spec = AppSpec::<Desktop> {
        families: (FONT_UI, FONT_MONO),
        ..AppSpec::without_init("Rewire Agent", (840., 570.), view)
    };
    let args = [
        "--snap",
        "overview.png",
        "--at",
        "0.95",
        "--scale",
        "1.25",
        "--tree",
        "overview.json",
    ];
    let (mut s, _rx) = fixture();
    std::mem::swap(&mut rt.state, &mut s);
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
fn narrow_rail_and_checked_delivery_keep_the_draft_and_request() {
    let (mut rt, _, rx) = start();
    let [x, y, w, h] = rect(&rt, "sidebar-handle").unwrap();
    rt.pointer_move(x + w / 2., y + h / 2.);
    rt.frame(1. / 60.);
    rt.pointer_down(x + w / 2., y + h / 2.);
    rt.pointer_move(x - 65., y + h / 2.);
    rt.frame(1. / 60.);
    rt.pointer_up(x - 65., y + h / 2.);
    settle(&mut rt);
    assert_eq!(rect(&rt, "sidebar").unwrap()[2], 168.);
    for group in ["active", "unread", "attention"] {
        let [left, _, width, _] = rect(&rt, &format!("overview-count-{group}")).unwrap();
        assert!(left >= 0. && left + width <= 168. && width >= 32.);
    }
    press(&mut rt, "overview");
    press(&mut rt, "overview-checked");
    assert!(rt.state.overview.uncertain.is_empty());
    assert_eq!(rt.state.draft.text, "保留这份草稿");
    assert!(!rx.try_iter().any(|a| matches!(a, Action::Open(_))));
}

#[test]
fn opening_a_long_history_reveals_the_first_unread_without_acknowledging_the_tail() {
    let (mut rt, _, _) = start();
    press(&mut rt, "overview");
    press(&mut rt, "overview-unread-b");
    rt.update(|s, tx| {
        let mut event = update(Some("b"), true);
        let Event::Chat(page, _, _) = &mut event else {
            unreachable!()
        };
        let turns = page.view.as_mut().unwrap().turns.as_mut().unwrap();
        let first = turns[0].clone();
        *turns = (0..32)
            .map(|idx| {
                let mut t = first.clone();
                t.id = match idx {
                    5 => "call-b".into(),
                    31 => "newer".into(),
                    _ => format!("history-{idx}"),
                };
                t
            })
            .collect();
        s.receive_directory(event, tx);
        reveal(s, tx);
    });
    settle(&mut rt);
    focus(&rt.state, true);
    let [_, top, _, viewport] = rect(&rt, "turns-b").unwrap();
    let [_, y, _, height] = rect(&rt, "seen-call-b").unwrap();
    assert!(
        y >= top - 1. && y + height <= top + viewport + 1.,
        "target {y} height {height} viewport {top} {viewport}"
    );
    assert_eq!(acknowledgements(&rt.state), vec!["call-b"]);
    rt.update(|_, tx| tx.scroll_to_bottom_instant("turns-b"));
    settle(&mut rt);
    focus(&rt.state, true);
    assert_eq!(acknowledgements(&rt.state), vec!["newer"]);
}
