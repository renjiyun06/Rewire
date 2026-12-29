use super::*;
use crate::account::chats::History;
use crate::account::{Identity, Problem};
use crate::desktop::tests::{
    caption_tests::{key, press, settle},
    fixture, update,
};
use rune::{Env, Key, Runtime};
use std::sync::mpsc::{Receiver, channel};

fn inbox() -> Inbox {
    Inbox {
        revision: "1".into(),
        writable: true,
        contacts: vec!["lee".into(), "chen".into(), "viewer".into()],
        threads: vec![
            Thread {
                id: "one".into(),
                peer: "chen".into(),
                subject: "产品发布".into(),
                count: 2,
                unread: 0,
            },
            Thread {
                id: "two".into(),
                peer: "lee".into(),
                subject: String::new(),
                count: 0,
                unread: 3,
            },
        ],
    }
}
fn user(owner: bool) -> (Runtime<Desktop>, Receiver<Command>) {
    let (mut s, _rx) = fixture();
    s.receive(update(Some("a"), true));
    s.draft = TextEdit::new("会话草稿");
    let (tx, rx) = channel();
    s.login.sender = Some(tx);
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    rt.update(move |s, tx| {
        login::receive(
            s,
            tx,
            0,
            Ok(Identity {
                name: "demo".into(),
                owner,
            }),
        );
        s.direct.inbox = inbox();
    });
    settle(&mut rt);
    (rt, rx)
}
fn has(rt: &Runtime<Desktop>, k: &str) -> bool {
    rt.elements().iter().any(|e| e.key.as_deref() == Some(k))
}
fn history() -> History {
    History {
        count: 2,
        messages: vec![
            Line {
                number: 1,
                author: "demo".into(),
                text: "今天下午有空看一下报价吗？".into(),
                time: 1798441200,
            },
            Line {
                number: 2,
                author: "chen".into(),
                text: "可以，下午两点见。".into(),
                time: 1798441260,
            },
        ],
    }
}
fn read(rt: &mut Runtime<Desktop>, rx: &Receiver<Command>) {
    press(rt, "dm-row-one");
    let Command::Chat(attempt, query @ Query::History { .. }) = rx.try_recv().unwrap() else {
        panic!()
    };
    rt.update(move |s, tx| receive(s, tx, attempt, query, Ok(Reply::Messages(history()))));
    settle(rt);
    assert!(has(rt, "dm-line-one-1") && has(rt, "dm-line-one-2"));
}

#[test]
fn hosts_and_chats_fold_independently_of_messages_and_drafts() {
    let (mut rt, rx) = user(true);
    assert!(has(&rt, "item-a"));
    press(&mut rt, "host-fold-a");
    assert!(!has(&rt, "item-a") && has(&rt, "host-more-a"));
    assert!(rt.state.host.is_none() && rt.state.in_chat());
    press(&mut rt, "host-more-a");
    press(&mut rt, "host-status");
    assert!(has(&rt, "host-page") && !has(&rt, "item-a"));
    press(&mut rt, "host-fold-a");
    assert!(has(&rt, "host-page") && has(&rt, "item-a"));
    read(&mut rt, &rx);
    press(&mut rt, "dm-text-one");
    key(&mut rt, Key::Text("那就两点见。".into()));
    press(&mut rt, "dm-fold");
    press(&mut rt, "host-fold-a");
    assert!(has(&rt, "dm-pane") && !has(&rt, "dm-row-one") && !has(&rt, "item-a"));
    assert_eq!(rt.state.direct.draft().edit.text, "那就两点见。");
    press(&mut rt, "dm-fold");
    press(&mut rt, "dm-row-two");
    assert!(rt.state.direct.draft().edit.text.is_empty());
    press(&mut rt, "dm-row-one");
    assert_eq!(rt.state.direct.draft().edit.text, "那就两点见。");
    press(&mut rt, "item-b");
    assert!(rt.state.direct.current().is_none());
    assert_eq!(rt.state.drafts["a"].edit.text, "会话草稿");
}

#[test]
fn guest_contacts_subject_and_logout_never_mount_the_node_tree() {
    let (mut rt, rx) = user(false);
    for k in [
        "main-panel",
        "host-more-a",
        "sidebar",
        "item-a",
        "menu-view",
        "options",
    ] {
        assert!(!has(&rt, k))
    }
    press(&mut rt, "dm-new");
    press(&mut rt, "dm-peer");
    assert!(has(&rt, "dm-option-1"));
    key(&mut rt, Key::Down);
    key(&mut rt, Key::Enter);
    assert_eq!(rt.state.direct.dialog.as_ref().unwrap().peer, "chen");
    press(&mut rt, "dm-subject");
    key(&mut rt, Key::Text("报价确认".into()));
    press(&mut rt, "dm-start");
    let Command::Chat(attempt, q @ Query::Create { .. }) = rx.try_recv().unwrap() else {
        panic!()
    };
    assert!(matches!(&q,Query::Create{subject,peer,..} if subject=="报价确认"&&peer=="chen"));
    rt.update(move |s, tx| {
        receive(s, tx, attempt, q, Ok(Reply::Written("two".into())));
        receive(
            s,
            tx,
            attempt,
            Query::List {
                revision: String::new(),
            },
            Ok(Reply::Inbox(inbox())),
        );
    });
    settle(&mut rt);
    assert!(has(&rt, "dm-text-two"));
    press(&mut rt, "member-logout");
    rt.update(move |s, tx| {
        receive(
            s,
            tx,
            attempt,
            Query::List {
                revision: String::new(),
            },
            Ok(Reply::Inbox(inbox())),
        )
    });
    assert!(rt.state.direct.inbox.threads.is_empty() && rt.state.direct.drafts.is_empty());
    assert!(!has(&rt, "dm-pane") && !has(&rt, "main-panel"));
}

#[test]
fn retry_has_one_nonce_and_a_late_receipt_keeps_later_edits() {
    let (mut rt, rx) = user(false);
    read(&mut rt, &rx);
    press(&mut rt, "dm-text-one");
    key(&mut rt, Key::Text("已确认".into()));
    key(&mut rt, Key::Enter);
    let Command::Chat(id, q @ Query::Send { .. }) = rx.try_recv().unwrap() else {
        panic!()
    };
    let Query::Send { request: first, .. } = q.clone() else {
        panic!()
    };
    rt.update(move |s, tx| receive(s, tx, id, q, Err(Error::Network)));
    settle(&mut rt);
    press(&mut rt, "dm-send");
    let Command::Chat(_, retry) = rx.try_recv().unwrap() else {
        panic!()
    };
    assert!(matches!(&retry,Query::Send{request,..} if request==&first));
    press(&mut rt, "dm-text-one");
    key(&mut rt, Key::Text("，请发给我".into()));
    let later = rt.state.direct.draft().edit.text.clone();
    rt.update(move |s, tx| receive(s, tx, id, retry, Ok(Reply::Written("one".into()))));
    assert!(!later.is_empty());
    assert_eq!(rt.state.direct.draft().edit.text, later);
    rt.update(move |s, tx| login::receive(s, tx, id, Err(Problem::Expired)));
    settle(&mut rt);
    assert!(!has(&rt, "dm-pane") && rt.state.direct.inbox.threads.is_empty());
    assert!(has(&rt, "login-name"));
}

#[cfg(feature = "ui-preview")]
#[test]
#[ignore = "renders isolated desktop fixtures"]
fn preview_account_chat() {
    let mode = std::env::var("DM_PREVIEW").unwrap_or_default();
    let (mut rt, rx) = user(!mode.contains("member"));
    read(&mut rt, &rx);
    rt.state.direct.drafts.get_mut("one").unwrap().edit = TextEdit::new("那我们两点见。");
    if mode.contains("dialog") {
        press(&mut rt, "dm-new");
        press(&mut rt, "dm-peer");
    }
    if mode.contains("fold") {
        press(&mut rt, "host-fold-a");
    }
    let small = mode.contains("small");
    let size = if small { (740., 535.) } else { (1060., 680.) };
    let spec = AppSpec::<Desktop> {
        families: (FONT_UI, FONT_MONO),
        ..AppSpec::without_init("Rewire Agent", size, view)
    };
    let args = [
        "--snap",
        "screen.png",
        "--at",
        "0.95",
        "--scale",
        if small { "1.25" } else { "1" },
        "--tree",
        "screen.json",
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

// Poll and history responses can arrive on different UI frames. A hidden
// window, older reading position or different topic must not send a receipt.
#[test]
fn reads_follow_the_visible_tail_and_history_pages_stay_ordered() {
    let (mut rt, rx) = user(true);
    rt.state.direct.inbox.threads[0].unread = 2;
    rt.state.direct.inbox.threads[0].count = 52;
    rt.update(|s, tx| poll(s, 10., tx));
    let Command::Chat(id, list @ Query::List { .. }) = rx.try_recv().unwrap() else {
        panic!()
    };
    rt.update(move |s, tx| receive(s, tx, id, list, Ok(Reply::NoChange)));
    assert!(rx.try_recv().is_err());
    press(&mut rt, "dm-row-one");
    let Command::Chat(_, q @ Query::History { .. }) = rx.try_recv().unwrap() else {
        panic!()
    };
    rt.update(move |s, tx| {
        let mut page = history();
        page.count = 52;
        for line in &mut page.messages {
            line.number += 50
        }
        receive(s, tx, id, q, Ok(Reply::Messages(page)));
    });
    settle(&mut rt);
    press(&mut rt, "dm-older");
    let Command::Chat(
        _,
        q @ Query::History {
            before: Some(51), ..
        },
    ) = rx.try_recv().unwrap()
    else {
        panic!()
    };
    let first = History {
        count: 52,
        messages: (1..=50)
            .map(|number| Line {
                number,
                time: 1798441100,
                text: "记录".into(),
                author: "chen".into(),
            })
            .collect(),
    };
    rt.update(move |s, tx| receive(s, tx, id, q, Ok(Reply::Messages(first))));
    settle(&mut rt);
    let d = &mut rt.state.direct;
    assert_eq!(d.feed.lines.len(), 52);
    assert_eq!((d.feed.first(), d.feed.last()), (1, 52));
    d.feed.far = false;
    d.hide();
    mark_read(&mut rt.state);
    rt.state.direct.focused.set(true);
    rt.state.direct.feed.far = true;
    mark_read(&mut rt.state);
    assert!(rx.try_recv().is_err());
    rt.state.direct.feed.far = false;
    mark_read(&mut rt.state);
    mark_read(&mut rt.state);
    assert!(matches!(
        rx.try_recv(),
        Ok(Command::Chat(_, Query::Read { through: 52, .. }))
    ));
    assert!(rx.try_recv().is_err());
    press(&mut rt, "toggle-sidebar");
    assert!(has(&rt, "dm-unread"));
}

#[test]
fn read_only_chat_cannot_create_or_send() {
    let (mut rt, rx) = user(false);
    rt.state.direct.inbox.writable = false;
    read(&mut rt, &rx);
    rt.state.direct.drafts.get_mut("one").unwrap().edit = TextEdit::new("草稿");
    send(&mut rt.state, "one");
    rt.update(start_dialog);
    assert!(!rt.state.direct.creating());
    assert!(rx.try_recv().is_err());
}
