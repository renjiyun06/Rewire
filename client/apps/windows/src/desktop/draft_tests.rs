use super::activity_tests::{press, rect, settle};
use crate::wire::Outgoing;
use rune::{
    ClipboardContent, ClipboardImage, ClipboardOffer, Env, Ime, Key, KeyEvent, Mods, Runtime,
};
use std::path::Path;
use std::sync::mpsc::Receiver;
use std::time::{Duration, Instant};

fn window() -> (Runtime<Desktop>, Receiver<Action>) {
    let (mut state, rx) = fixture();
    state.receive(update(Some("a"), true));
    let mut rt = Runtime::new(state, view, (940., 680.), Env::new(true, 1.));
    settle(&mut rt);
    (rt, rx)
}

fn switch(rt: &mut Runtime<Desktop>, rx: &Receiver<Action>, id: &str) {
    let previous = rt.state.selected.clone();
    press(rt, &format!("item-{id}"));
    assert!(matches!(rx.try_recv(), Ok(Action::Open(target)) if target == id));
    rt.update(|s, _| {
        s.receive(update(Some(&previous), false));
        assert_eq!(s.selected, id);
        s.receive(update(Some(id), true));
    });
    settle(rt);
}

fn key(rt: &mut Runtime<Desktop>, key: Key) {
    rt.key(KeyEvent {
        key,
        mods: Default::default(),
    });
    settle(rt);
}

fn paste_offer(rt: &mut Runtime<Desktop>, offer: ClipboardOffer) {
    let clipboard = rune::clipboard::memory();
    clipboard.set_offer(offer);
    rt.use_clipboard(&clipboard);
    // The desktop host requests a clipboard read on the physical shortcut.
    let mods = Mods {
        ctrl: true,
        ..Mods::CMD
    };
    rt.physical_with_fallback(
        rune::PhysicalInput::Key {
            key: rune::PhysicalKeyCode::KeyV,
            mods,
            pressed: true,
            repeat: false,
            text: None,
            consumed_mods: Default::default(),
        },
        Some(KeyEvent {
            key: Key::Command('v'),
            mods,
        }),
    );
    rt.frame(1. / 60.);
    settle(rt);
}

fn finish_attachment(rt: &mut Runtime<Desktop>) {
    let start = Instant::now();
    while rt.state.media.busy() {
        assert!(start.elapsed() < Duration::from_secs(5));
        thread::sleep(Duration::from_millis(2));
        rt.update(|s, tx| {
            composer::poll(s, tx);
        });
    }
    settle(rt);
}

#[test]
fn paste_files_prefers_originals_and_sends_in_caret_order_only_on_submit() {
    let (mut rt, rx) = window();
    press(&mut rt, "draft-a");
    rt.paste("前后");
    settle(&mut rt);
    key(&mut rt, Key::Left);
    let root = Path::new(env!("CARGO_MANIFEST_DIR"))
        .ancestors()
        .nth(2)
        .unwrap();
    let preview = ClipboardImage::from_rgba(1, 1, &[1, 2, 3, 255]).unwrap();
    paste_offer(
        &mut rt,
        ClipboardOffer::new()
            .files([root.join("assets/rewire.png"), root.join("VERSION")])
            .image(&preview)
            .text("剪贴板预览"),
    );
    finish_attachment(&mut rt);
    assert!(
        rt.state.media.status.is_empty(),
        "{}",
        rt.state.media.status
    );
    assert_eq!(rt.state.draft.pills().count(), 2);
    assert!(rx.try_recv().is_err());
    key(&mut rt, Key::Text("中".into()));
    press(&mut rt, "send");
    let Action::Send(id, msg) = rx.try_recv().unwrap() else {
        panic!()
    };
    assert_eq!(id, "a");
    assert_eq!(msg.text, "前中后");
    assert!(matches!(
        &msg.parts[..],
        [Outgoing::Text { text: head },
         Outgoing::File { name: first, data: a },
         Outgoing::File { name: second, data: b },
         Outgoing::Text { text: tail }]
            if head == "前" && tail == "中后" && first == "rewire.png"
            && a.0.as_ref() == LOGO && second == "VERSION"
            && b.0.as_ref() == include_bytes!("../../../../VERSION")
    ));
}

#[test]
fn paste_screenshot_is_one_removable_png_and_plain_paths_stay_text() {
    let (mut rt, rx) = window();
    press(&mut rt, "draft-a");
    let path = concat!(concat!(env!("CARGO_MANIFEST_DIR"), "/../.."), "/VERSION");
    paste_offer(&mut rt, ClipboardOffer::new().text(path));
    assert_eq!(rt.state.draft.text, path);
    let image = ClipboardImage::from_rgba(1, 1, &[200, 5, 3, 128]).unwrap();
    paste_offer(&mut rt, ClipboardOffer::new().image(&image));
    let (text, parts) = composer::payload(&rt.state).unwrap();
    assert_eq!(text, path);
    assert!(matches!(
        &parts[..],
        [Outgoing::Text { .. }, Outgoing::File { name, data }]
            if name.ends_with(".png") && data.0.as_ref() == image.png()
    ));
    key(&mut rt, Key::Backspace);
    assert_eq!(rt.state.draft.text, path);
    assert_eq!(rt.state.draft.pills().count(), 0);
    assert!(rx.try_recv().is_err());
}

#[test]
fn paste_batch_with_folder_missing_file_or_excess_count_leaves_draft_intact() {
    let (mut rt, rx) = window();
    press(&mut rt, "draft-a");
    rt.paste("保留");
    settle(&mut rt);
    let root = Path::new(env!("CARGO_MANIFEST_DIR"))
        .ancestors()
        .nth(2)
        .unwrap();
    let file = root.join("VERSION");
    for (paths, reason) in [
        (vec![file.clone(), root.to_owned()], "文件夹"),
        (
            vec![file.clone(), root.join("missing-attachment.tmp")],
            "读取",
        ),
        (vec![file; 17], "16"),
    ] {
        rt.paste_content(ClipboardContent::new("预览").with_files(paths));
        settle(&mut rt);
        finish_attachment(&mut rt);
        assert!(
            rt.state.media.status.contains(reason),
            "{}",
            rt.state.media.status
        );
        assert_eq!(rt.state.draft.text, "保留");
        assert_eq!(rt.state.draft.pills().count(), 0);
    }
    assert!(rx.try_recv().is_err());
}

#[test]
fn paste_files_respects_remaining_bytes_and_original_session() {
    let (mut rt, rx) = window();
    press(&mut rt, "draft-a");
    let file = Path::new(env!("CARGO_MANIFEST_DIR"))
        .ancestors()
        .nth(2)
        .unwrap()
        .join("VERSION");
    rt.paste_content(ClipboardContent::new("").with_files([file.clone()]));
    settle(&mut rt);
    switch(&mut rt, &rx, "b");
    assert!(rt.state.draft.text.is_empty() && !rt.state.media.busy());
    switch(&mut rt, &rx, "a");
    finish_attachment(&mut rt);
    assert_eq!(rt.state.draft.pills().count(), 1);
    let at = rt.state.draft.focus;
    // Leave space for exactly one of the two files. Neither may be inserted.
    let fill = 8 * 1024 * 1024 - 2 * include_bytes!("../../../../VERSION").len();
    composer::insert(&mut rt.state, at, "已有.bin".into(), vec![0; fill], false).unwrap();
    settle(&mut rt);
    press(&mut rt, "draft-a");
    rt.paste_content(ClipboardContent::new("").with_files([file.clone(), file]));
    settle(&mut rt);
    finish_attachment(&mut rt);
    assert!(rt.state.media.status.contains("8 MiB"));
    assert_eq!(rt.state.draft.pills().count(), 2);
    let image = ClipboardImage::from_rgba(1, 1, &[1, 2, 3, 255]).unwrap();
    paste_offer(&mut rt, ClipboardOffer::new().image(&image));
    assert_eq!(rt.state.draft.pills().count(), 2);
    assert!(rx.try_recv().is_err());
}

#[test]
fn paste_attachments_cannot_bypass_the_recording_lock() {
    let (mut rt, rx) = window();
    press(&mut rt, "draft-a");
    rt.paste("录音前");
    settle(&mut rt);
    let _mic = composer::simulate(&mut rt.state);
    settle(&mut rt);
    let image = ClipboardImage::from_rgba(1, 1, &[1, 2, 3, 255]).unwrap();
    paste_offer(&mut rt, ClipboardOffer::new().image(&image).text("预览"));
    assert_eq!(rt.state.draft.text, "录音前");
    assert!(rt.state.media.busy());
    assert_eq!(rt.state.draft.pills().count(), 0);
    assert!(rx.try_recv().is_err());
}

#[test]
fn sidebar_round_trip_keeps_typed_text_selection_and_send_target() {
    let (mut rt, rx) = window();
    press(&mut rt, "draft-a");
    rt.ime(Ime::Commit("甲会话".into()));
    settle(&mut rt);
    key(&mut rt, Key::Text("A".into()));
    key(&mut rt, Key::Left);
    assert_eq!(rt.state.draft.text, "甲会话A");
    assert_eq!(rt.state.draft.focus, "甲会话".len());
    switch(&mut rt, &rx, "b");
    assert!(rt.state.draft.text.is_empty());
    assert!(rect(&rt, "has-draft-a").is_some());
    assert!(rect(&rt, "has-draft-b").is_none());
    press(&mut rt, "draft-b");
    rt.paste("乙会话\n第二行");
    settle(&mut rt);
    for _ in 0..3 {
        switch(&mut rt, &rx, "a");
        assert_eq!(rt.state.draft.text, "甲会话A");
        assert_eq!(rt.state.draft.focus, "甲会话".len());
        assert!(
            rt.elements().iter().any(
                |e| e.key.as_deref() == Some("draft-a") && e.text.as_deref() == Some("甲会话A")
            )
        );
        switch(&mut rt, &rx, "b");
        assert_eq!(rt.state.draft.text, "乙会话\n第二行");
    }
    press(&mut rt, "send");
    let Action::Send(id, msg) = rx.try_recv().unwrap() else {
        panic!()
    };
    assert_eq!(id, "b");
    assert_eq!(msg.text, "乙会话\n第二行");
    let mut ack = update(Some("b"), true);
    if let Event::Chat(_, sent, _) = &mut ack {
        *sent = Some(msg);
    }
    rt.update(|s, _| s.receive(ack));
    settle(&mut rt);
    assert!(rt.state.draft.text.is_empty());
    switch(&mut rt, &rx, "a");
    assert_eq!(rt.state.draft.text, "甲会话A");
    assert!(rect(&rt, "has-draft-b").is_none());
}

#[test]
fn late_receipt_does_not_discard_retyped_identical_text() {
    let (mut rt, rx) = window();
    press(&mut rt, "draft-a");
    key(&mut rt, Key::Text("好".into()));
    press(&mut rt, "send");
    let Action::Send(_, msg) = rx.try_recv().unwrap() else {
        panic!()
    };
    rt.update(|s, _| {
        s.receive(Event::SyncError("超时".into(), true));
        s.receive(update(Some("a"), false));
    });
    settle(&mut rt);
    press(&mut rt, "draft-a");
    key(&mut rt, Key::End);
    key(&mut rt, Key::Backspace);
    key(&mut rt, Key::Text("好".into()));
    switch(&mut rt, &rx, "b");
    assert!(rt.state.send_issue.is_none());
    switch(&mut rt, &rx, "a");
    assert!(rt.state.send_issue.is_some());
    let mut ack = update(Some("a"), false);
    if let Event::Chat(page, _, _) = &mut ack {
        page.view.as_mut().unwrap().turns.as_mut().unwrap()[0].request = Some(msg.request);
    }
    rt.update(|s, _| s.receive(ack));
    settle(&mut rt);
    assert!(rt.state.sent.is_empty() && rt.state.send_issue.is_none());
    assert_eq!(rt.state.draft.text, "好");
    assert!(rx.try_recv().is_err());
}

#[test]
fn recording_finishing_during_switch_returns_only_to_original_draft() {
    let (mut rt, rx) = window();
    press(&mut rt, "draft-a");
    rt.paste("先说");
    settle(&mut rt);
    let mut mic = composer::simulate(&mut rt.state);
    for _ in 0..6 {
        mic.feed(700);
    }
    rt.update(|s, tx| {
        composer::poll(s, tx);
    });
    settle(&mut rt);
    press(&mut rt, "finish-voice");
    assert_eq!(mic.commands.try_recv().unwrap(), recording::Input::Finish);
    switch(&mut rt, &rx, "b");
    mic.complete();
    rt.update(|s, tx| {
        composer::poll(s, tx);
    });
    assert!(!rt.state.media.busy() && rt.state.draft.text.is_empty());
    switch(&mut rt, &rx, "a");
    rt.update(|s, tx| {
        composer::poll(s, tx);
    });
    settle(&mut rt);
    let (text, parts) = composer::payload(&rt.state).unwrap();
    assert_eq!(text, "先说");
    assert!(matches!(
        &parts[..],
        [Outgoing::Text { .. }, Outgoing::Voice { .. }]
    ));
    assert!(
        rt.elements()
            .iter()
            .all(|e| !e.text.as_deref().unwrap_or("").contains("点语音试听"))
    );
    key(&mut rt, Key::Backspace);
    assert_eq!(rt.state.draft.text, "先说");
    assert_eq!(rt.state.draft.pills().count(), 0);
}

#[test]
fn file_and_active_recording_survive_interleaved_session_switches() {
    let (mut rt, rx) = window();
    press(&mut rt, "draft-a");
    rt.paste("前后");
    settle(&mut rt);
    key(&mut rt, Key::Left);
    let finish_file = composer::simulate_file(&mut rt.state);
    switch(&mut rt, &rx, "b");
    let mut mic = composer::simulate(&mut rt.state);
    for _ in 0..6 {
        mic.feed(500);
    }
    finish_file();
    switch(&mut rt, &rx, "a");
    assert_eq!(mic.commands.try_recv().unwrap(), recording::Input::Finish);
    mic.complete();
    rt.update(|s, tx| {
        composer::poll(s, tx);
    });
    settle(&mut rt);
    let (text, parts) = composer::payload(&rt.state).unwrap();
    assert_eq!(text, "前后");
    assert!(matches!(&parts[..],
        [Outgoing::Text { text: left }, Outgoing::File { name, data }, Outgoing::Text { text: right }]
        if left == "前" && right == "后" && name == "原稿.txt" && data.0.as_ref() == [1, 2, 3]));
    press(&mut rt, "send");
    let Action::Send(_, msg) = rx.try_recv().unwrap() else {
        panic!()
    };
    let mut ack = update(Some("a"), true);
    if let Event::Chat(_, sent, _) = &mut ack {
        *sent = Some(msg);
    }
    rt.update(|s, _| s.receive(ack));
    settle(&mut rt);
    switch(&mut rt, &rx, "b");
    rt.update(|s, tx| {
        composer::poll(s, tx);
    });
    settle(&mut rt);
    let (text, parts) = composer::payload(&rt.state).unwrap();
    assert!(text.is_empty());
    assert!(matches!(&parts[..], [Outgoing::Voice { .. }]));
    assert!(rx.try_recv().is_err());
}
