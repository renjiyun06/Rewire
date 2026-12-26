use activity_tests::{press, rect, settle};
use rune::{Env, Runtime};
use serde_json::json;

pub(super) fn example(s: &mut Desktop, name: &str) {
    let paused = name == "cancel-paused";
    let done = name == "cancel-done";
    let remote = paused || name == "cancel-remote";
    activity_tests::example(
        s,
        if remote {
            "activity-remote"
        } else {
            "activity-bar"
        },
    );
    let now = std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .unwrap()
        .as_secs();
    let state = if paused { "suspended" } else { "running" };
    s.can_start_context = false;
    s.turns[1].state = state.into();
    let mut next = s.turns[1].clone();
    next.id = "next".into();
    next.question = "只检查今天的切换记录。".into();
    next.state = "queued".into();
    next.at = MessageTime::from_seconds(1798105320);
    if paused || done {
        s.turns.push(next);
    }
    for session in s.groups.iter_mut().flat_map(|g| &mut g.sessions) {
        session.pending = session.id == s.selected && !done;
        session.busy = session.pending;
        session.paused = session.pending && paused;
        session.waiting = usize::from(session.paused);
    }
    if done {
        s.pending = false;
        s.can_start_context = true;
        s.control = Some(
            serde_json::from_value(json!({
                "version":"v1","online":true,"paused":false,"busy":false,"supported":true,
                "currentCall":null,"waitingCalls":[]
            }))
            .unwrap(),
        );
        s.turns[1].state = "cancelled".into();
        s.turns[1].answer = "本次调用已取消。".into();
        s.turns[2].state = "completed".into();
        s.turns[2].answer = "今天共切换 12 次，每次都保留了对应会话的草稿。".into();
        s.turns[2].answered_at = MessageTime::from_seconds(1798105352);
        return;
    }
    let waiting = if paused {
        json!([{"id":"next","summary":s.turns[2].question,
        "state":"queued","source":"桌面对话","async":false,"selector":"replyTo:","at":now-12}])
    } else {
        json!([])
    };
    s.control = Some(
        serde_json::from_value(json!({
            "version":"v1","online":true,"paused":paused,"busy":true,"supported":true,
            "currentCall":{"id":"sample","state":state,"canCancel":true,
                "summary":s.turns[1].question,"at":now-42,"source":"桌面对话",
                "selector":"replyTo:","async":false},
            "waitingCalls":waiting
        }))
        .unwrap(),
    );
    s.bind_transcript(None);
    if paused {
        s.show_transcript(true);
    }
}

#[test]
fn click_is_single_use_and_independent_of_pause_send_and_details() {
    for (name, key, id) in [
        ("cancel-running", "activity-cancel", "a"),
        ("cancel-paused", "queue-cancel", "b"),
        ("cancel-remote", "activity-cancel", "b"),
    ] {
        for (size, scale) in [((740., 535.), 1.), ((940., 680.), 1.5)] {
            let (mut s, rx) = fixture();
            s.receive(update(Some(id), true));
            example(&mut s, name);
            let mut rt = Runtime::new(s, view, size, Env::new(true, scale));
            settle(&mut rt);
            assert!(rt.state.can_send());
            assert!(rect(&rt, "session-toggle").is_some());
            if name == "cancel-paused" {
                assert!(rect(&rt, "activity-cancel").is_none());
                assert!(rect(&rt, "call-next").is_some());
                assert_eq!(
                    rt.elements()
                        .iter()
                        .filter(|e| e.text.as_deref() == Some("取消本次"))
                        .count(),
                    1
                );
            }
            if name == "cancel-running" {
                let clock = rect(&rt, "activity-elapsed").unwrap();
                assert!(clock[0] + clock[2] <= rect(&rt, key).unwrap()[0]);
            }
            let initial = rect(&rt, key).unwrap();
            press(&mut rt, key);
            assert!(
                matches!(rx.try_recv(), Ok(Action::Cancel { id: session, binding, version, call_id })
                if session == id && binding == format!("binding/{id}") && version == "v1" && call_id == "sample")
            );
            assert_eq!(initial, rect(&rt, key).unwrap());
            assert!(
                rt.elements()
                    .iter()
                    .any(|e| e.text.as_deref() == Some("正在取消…"))
            );
            press(&mut rt, key);
            assert!(rx.try_recv().is_err() && rect(&rt, "activity-list-sample").is_none());
            assert_eq!(rt.state.draft.text, "继续查看这个会话");
            rt.update(move |s, _| s.receive(update(Some(id), true)));
            settle(&mut rt);
            assert!(rt.state.cancelling.is_none() && !rt.state.working && rect(&rt, key).is_none());
            assert_eq!(rt.state.draft.text, "继续查看这个会话");
        }
    }
}

#[test]
fn cancelled_mark_follows_original_even_with_later_messages_or_missing_date() {
    let (mut s, _) = fixture();
    s.receive(update(Some("a"), true));
    example(&mut s, "cancel-done");
    let mut rt = Runtime::new(s, view, (940., 680.), Env::new(true, 1.));
    settle(&mut rt);
    assert!(rect(&rt, "activity-live").is_none() && rect(&rt, "reply-1").is_none());
    assert!(rect(&rt, "ask-1-time").unwrap()[1] < rect(&rt, "ask-2").unwrap()[1]);
    assert!(rect(&rt, "reply-2").is_some());
    rt.update(|s, _| s.turns[1].at = MessageTime::default());
    settle(&mut rt);
    assert!(
        rt.elements()
            .iter()
            .any(|e| e.key.as_deref() == Some("ask-1-time") && e.text.as_deref() == Some("已取消"))
    );
}

#[test]
fn program_without_chat_row_and_older_servers() {
    let (mut s, _) = fixture();
    s.receive(update(Some("b"), true));
    example(&mut s, "cancel-remote");
    s.turns.clear();
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    settle(&mut rt);
    assert!(rect(&rt, "activity-cancel").is_some());
    rt.update(|s, _| {
        s.control
            .as_mut()
            .unwrap()
            .current_call
            .as_mut()
            .unwrap()
            .can_cancel = false
    });
    settle(&mut rt);
    assert!(rect(&rt, "activity-cancel").is_none());
}
