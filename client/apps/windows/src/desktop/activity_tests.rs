use crate::activity::{Status, Timeline};
use rune::{Env, Key, KeyEvent, Runtime};
use serde_json::json;

pub(super) fn example(s: &mut Desktop, name: &str) {
    let done = name == "activity-done";
    let failed = name == "activity-failed";
    let remote = name == "activity-remote";
    let target = if remote { "b" } else { "a" };
    s.select(target);
    s.profile = Some(execution_ui::sample());
    s.binding = Some(format!("binding/{target}"));
    s.pending = !done;
    for g in &mut s.groups {
        for session in &mut g.sessions {
            session.pending = (!done && session.id == "a") || (remote && session.id == "b");
        }
    }
    s.turns = vec![
        Turn {
            reply_files: vec![],
            context_after: false,
            request: None,
            id: "last".into(),
            at: MessageTime::from_seconds(1798105124),
            answered_at: MessageTime::from_seconds(1798105212),
            parts: Vec::new(),
            phase: String::new(),
            question: "同名会话的草稿怎么区分？".into(),
            answer: "两台电脑各有一个「开发」会话。我会按会话编号核对每条草稿的去向。".into(),
            state: "completed".into(),
        },
        Turn {
            reply_files: vec![],
            context_after: false,
            request: None,
            id: "sample".into(),
            at: MessageTime::from_seconds(1798105290),
            answered_at: if done {
                MessageTime::from_seconds(1798105365)
            } else {
                MessageTime::default()
            },
            parts: Vec::new(),
            phase: String::new(),
            question: "帮我核对这 120 份切换记录，看看草稿有没有串到另一个「开发」里。".into(),
            answer: if done {
                "核对完成。两台电脑各有 60 份记录，草稿都保留在原来的会话里。"
            } else {
                ""
            }
            .into(),
            state: if done { "completed" } else { "running" }.into(),
        },
    ];
    s.draft = TextEdit::new("继续查看这个会话");
    let mut t = Timeline::new("a".into(), "sample".into());
    t.observe(&json!({"type":"commandExecution","commandActions":[{"type":"search"}],"durationMs":3500,"id":"search"}),true,3500);
    t.observe(&json!({"type":"agentMessage","phase":"commentary","id":"note","text":"两边各有 60 份记录。我先按会话编号配对，再核对草稿。","durationMs":600}),true,4100);
    for i in 1..=120 {
        t.observe(&json!({"type":"commandExecution","id":format!("f{i}"),"commandActions":[{"type":"read","name":format!("切换记录-{i:03}.json")}],"durationMs":150,"exitCode":if failed && i==119{1}else{0}}),true,4100+150*i);
    }
    t.observe(
        &json!({"type":"mcpToolCall","id":"tool","tool":"rewire_eval","durationMs":6200}),
        true,
        28300,
    );
    let last = json!({"type":"commandExecution","id":"compare"});
    t.observe(&last, false, 31500);
    t.elapsed = 42500;
    if done {
        t.observe(&last, true, 57100);
        t.end(Status::Done, 57100);
    }
    s.receive(Event::Progress(Arc::new(t)));
    if matches!(name, "activity-open" | "activity-failed" | "activity-group") {
        s.activity.open_example("sample", name == "activity-group");
    }
}
pub(super) fn settle(rt: &mut Runtime<Desktop>) {
    for _ in 0..120 {
        rt.frame(1. / 60.);
        if !rt.animating() {
            break;
        }
    }
}
pub(super) fn rect(rt: &Runtime<Desktop>, key: &str) -> Option<[f32; 4]> {
    rt.elements()
        .iter()
        .find(|el| el.key.as_deref() == Some(key))
        .map(|el| el.rect)
}
pub(super) fn press(rt: &mut Runtime<Desktop>, key: &str) {
    let [x, y, w, h] = rect(rt, key).unwrap_or_else(|| panic!("missing {key}"));
    let (x, y) = (x + w / 2., y + h / 2.);
    rt.pointer_move(x, y);
    rt.pointer_down(x, y);
    rt.pointer_up(x, y);
    settle(rt);
}
#[test]
fn activity_left_edge_toggles_details_without_a_chevron() {
    let (mut s, rx) = fixture();
    s.receive(update(Some("a"), true));
    example(&mut s, "activity-bar");
    let mut rt = Runtime::new(s, view, (940., 680.), Env::new(true, 1.5));
    settle(&mut rt);
    let [left, top, _, h] = rect(&rt, "activity-toggle").unwrap();
    let (x, y) = (left + SPACE_SM + 4., top + h / 2.);
    for opened in [false, true, false] {
        assert!(rect(&rt, "activity-chevron").is_none());
        assert_eq!(rect(&rt, "activity-list-sample").is_some(), opened);
        if opened {
            let title = rt
                .elements()
                .iter()
                .find(|e| e.text.as_deref() == Some("执行中") && (e.rect[1] - top).abs() < h)
                .unwrap()
                .rect;
            assert!((title[0] - left - SPACE_SM).abs() < 1.);
        } else {
            let viewport = rect(&rt, "activity-viewport-sample").unwrap();
            assert!((viewport[0] - left - SPACE_SM).abs() < 1.);
        }
        rt.pointer_move(x, y);
        rt.pointer_down(x, y);
        rt.pointer_up(x, y);
        settle(&mut rt);
    }
    assert!(rect(&rt, "activity-list-sample").is_some());
    assert!(rx.try_recv().is_err());
}

#[test]
fn activity_native_expand_scroll_escape_and_drafts() {
    for size in [(740., 535.), (940., 680.)] {
        let (mut s, rx) = fixture();
        s.receive(update(Some("a"), true));
        example(&mut s, "activity-bar");
        let mut rt = Runtime::new(s, view, size, Env::new(true, 1.));
        settle(&mut rt);
        let editor = rect(&rt, "editor").unwrap();
        assert!(rect(&rt, "reply-1").is_none());
        let strip = rect(&rt, "activity-live").unwrap();
        assert_eq!(strip[3], 28.);
        assert!(strip[1] + strip[3] <= editor[1]);
        assert!(rect(&rt, "activity-spinner").is_some());
        assert!(rt.animating());
        press(&mut rt, "activity-toggle");
        check_status(&rt, "activity-live");
        assert_eq!(rect(&rt, "activity-list-sample").unwrap()[3], 140.);
        assert_eq!(rect(&rt, "editor").unwrap(), editor);
        press(&mut rt, "activity-group-sample-3");
        assert!(rect(&rt, "activity-step-sample-3").is_some());
        assert!(rect(&rt, "activity-step-sample-122").is_some());
        assert!(rect(&rt, "activity-latest").is_some());
        check_status(&rt, "activity-live");
        press(&mut rt, "activity-latest");
        assert!(rect(&rt, "activity-latest").is_none());
        rt.key(KeyEvent {
            key: Key::Escape,
            mods: Default::default(),
        });
        settle(&mut rt);
        assert!(rect(&rt, "activity-list-sample").is_none());
        assert_eq!(rect(&rt, "editor").unwrap(), editor);
        assert_eq!(rt.state.draft.text, "继续查看这个会话");
        assert!(rx.try_recv().is_err());
    }
}
#[test]
fn activity_shows_only_matching_local_turns() {
    let (mut s, _rx) = fixture();
    s.receive(update(Some("a"), true));
    example(&mut s, "activity-remote");
    assert!(activity_ui::live(&s).is_none());
    let mut remote = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    settle(&mut remote);
    check_status(&remote, "activity-pending");
    assert!(rect(&remote, "activity-live").is_none());
    assert!(rect(&remote, "reply-1").is_none());
    let mut s = remote.state;
    s.select("a");
    assert_eq!(activity_ui::live(&s).unwrap().total, 124);
    s.groups[0].local = false;
    assert!(activity_ui::live(&s).is_none());
}

#[test]
fn forwarded_activity_offers_both_session_history_views() {
    let (mut s, _rx) = fixture();
    let page = |stream: &str| {
        let Event::Chat(mut page, _, _) = update(Some("b"), true) else {
            unreachable!()
        };
        let v = page.view.as_mut().unwrap();
        v.activity_stream = Some(stream.into());
        v.control = Some(
            serde_json::from_value(json!({
                "online":true,"paused":false,"busy":true,"supported":true,"version":"v",
                "currentCall":{"id":"sample","state":"running","source":"chat","summary":"task",
                    "selector":"replyTo:","at":123,"async":false},"waitingCalls":[]
            }))
            .unwrap(),
        );
        v.pending = true;
        v.turns = Some(vec![]);
        page
    };
    let p = page("first");
    let key = crate::activity::remote::Watch::for_page(&p).unwrap();
    s.receive(Event::Chat(p, None, true));
    let mut t = Timeline::new("b".into(), "sample".into());
    for i in 1..=3 {
        t.observe(
            &json!({"type":"fileChange","id":i.to_string(),"changes":[{"path":"main.rs"}]}),
            true,
            500 * i,
        );
    }
    let t = Arc::new(t);
    s.receive(Event::Remote(key.clone(), Some(t.clone())));
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    settle(&mut rt);
    check_status(&rt, "activity-live");
    assert!(rect(&rt, "activity-pending").is_none());
    press(&mut rt, "activity-toggle");
    press(&mut rt, "activity-group-sample-1");
    assert!(rect(&rt, "activity-step-sample-1").is_some());
    assert!(rect(&rt, "activity-step-sample-3").is_some());
    press(&mut rt, "transcript-grip");
    assert!(rect(&rt, "tab-queue").is_some());
    assert!(rect(&rt, "tab-activity").is_some());
    assert!(rect(&rt, "tab-journal").is_some());
    rt.state.receive(Event::Chat(page("resumed"), None, true));
    rt.state.receive(Event::Remote(key, Some(t.clone())));
    assert!(activity_ui::live(&rt.state).is_none());
    let resumed = crate::activity::remote::Watch::for_page(&page("resumed")).unwrap();
    rt.state
        .receive(Event::Remote(resumed.clone(), Some(t.clone())));
    assert!(activity_ui::live(&rt.state).is_some());
    rt.state.receive(Event::Remote(resumed.clone(), None));
    assert!(activity_ui::live(&rt.state).is_none());
    rt.state.select("a");
    rt.state.receive(Event::Remote(resumed, Some(t)));
    assert!(activity_ui::live(&rt.state).is_none());
}

#[test]
fn completion_removes_activity_before_or_after_the_reply() {
    for reply_first in [true, false] {
        let (mut s, _rx) = fixture();
        s.receive(update(Some("a"), true));
        example(&mut s, "activity-open");
        assert!(activity_ui::live(&s).is_some());
        if reply_first {
            s.turns[1].state = "completed".into();
            s.turns[1].answer = "核对完成".into();
        } else {
            let mut t = Timeline::new("a".into(), "sample".into());
            t.end(Status::Done, 57100);
            s.receive(Event::Progress(Arc::new(t)));
        }
        assert!(activity_ui::bar(&s, 535.).is_none());
        example(&mut s, "activity-done");
        let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
        settle(&mut rt);
        assert!(rt.elements().iter().all(|el| {
            !el.key
                .as_deref()
                .is_some_and(|k| k.starts_with("activity-"))
        }));
        assert!(rect(&rt, "reply-0").is_some() && rect(&rt, "reply-1").is_some());
        assert!(!rt.animating());
    }
}

#[test]
fn composer_animates_without_sidebar_or_progress_ticks() {
    let (mut s, _rx) = fixture();
    s.receive(update(Some("a"), true));
    s.sidebar_collapsed = true;
    let mut t = Timeline::new("a".into(), "check".into());
    s.receive(Event::Progress(Arc::new(t.clone())));
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    settle(&mut rt);
    assert!(rect(&rt, "activity-spinner").is_some() && rt.animating());
    t.end(Status::Stopped, 2000);
    rt.update(move |s, _| s.receive(Event::Progress(Arc::new(t))));
    settle(&mut rt);
    assert!(rect(&rt, "activity-spinner").is_none());
    assert!(!rt.animating());
}

fn progress(rt: &mut Runtime<Desktop>, t: &Timeline) {
    let t = Arc::new(t.clone());
    rt.update(move |s, tx| {
        tx.request_poll();
        s.receive(Event::Progress(t));
    });
}

fn check_status(rt: &Runtime<Desktop>, strip: &str) -> [f32; 4] {
    let [x, _, w, _] = rect(rt, strip).unwrap();
    let spinner = rect(rt, "activity-spinner").unwrap();
    assert!(
        (x + w - spinner[0] - spinner[2] - SPACE_SM).abs() < 1.,
        "{strip}: {spinner:?} vs {x} + {w}"
    );
    assert!(
        rt.elements()
            .iter()
            .filter_map(|el| el.text.as_deref())
            .all(|t| !t.contains("项活动") && !t.contains("启动 Codex"))
    );
    spinner
}

#[test]
fn activity_titles_scroll_up_inside_a_fixed_strip_and_ticks_stay_put() {
    for (size, scale) in [((740., 535.), 1.), ((940., 680.), 1.5), ((1440., 960.), 2.)] {
        let (mut s, _rx) = fixture();
        s.receive(update(Some("a"), true));
        let mut t = Timeline::new("a".into(), "roll".into());
        s.receive(Event::Progress(Arc::new(t.clone())));
        let mut rt = Runtime::new(s, view, size, Env::new(true, scale));
        rt.poll = Some(activity_ui::poll);
        settle(&mut rt);
        let spin = check_status(&rt, "activity-live");
        let editor = rect(&rt, "editor").unwrap();
        let viewport = rect(&rt, "activity-viewport-roll").unwrap();
        let time = rect(&rt, "activity-elapsed").unwrap();
        assert!(
            viewport[2] > 100.
                && viewport[0] + viewport[2] < time[0]
                && time[0] + time[2] < spin[0],
            "{viewport:?} {time:?} {spin:?}"
        );
        let toggle = rect(&rt, "activity-toggle").unwrap();
        assert!((viewport[0] - toggle[0] - SPACE_SM).abs() < 1.);
        assert!(rect(&rt, "activity-chevron").is_none());
        assert!(
            rt.elements()
                .iter()
                .any(|e| e.text.as_deref() == Some("正在处理…"))
        );
        t.observe(&json!({"id":"p","type":"agentMessage","phase":"commentary","text":"这是一条很长的活动说明".repeat(18)}),true,1240);
        progress(&mut rt, &t);
        let y = viewport[1];
        let mut both = false;
        for _ in 0..22 {
            rt.frame(1. / 60.);
            let a = rect(&rt, "activity-title-roll-0");
            let b = rect(&rt, "activity-title-roll-1");
            if let (Some(out), Some(new)) = (a, b)
                && out[1] < y - 1.
                && new[1] > y + 1.
            {
                assert!((new[1] - out[1] - viewport[3]).abs() < 1.5);
                both = true;
            }
        }
        assert!(
            both,
            "outgoing title must travel up with the incoming title"
        );
        assert!(rect(&rt, "activity-title-roll-0").is_none());
        assert_eq!(rect(&rt, "activity-title-roll-1").unwrap(), viewport);
        assert_eq!(check_status(&rt, "activity-live"), spin);
        assert_eq!(rect(&rt, "editor").unwrap(), editor);
        t.elapsed = 91_930;
        progress(&mut rt, &t);
        for _ in 0..9 {
            rt.frame(1. / 60.);
            assert_eq!(rect(&rt, "activity-title-roll-1").unwrap(), viewport);
        }
        assert!(
            rt.elements()
                .iter()
                .any(|e| e.text.as_deref() == Some("01:31"))
        );
        assert_eq!(check_status(&rt, "activity-live"), spin);
        t.elapsed = 3_723_999;
        progress(&mut rt, &t);
        settle(&mut rt);
        assert!(
            rt.elements()
                .iter()
                .any(|e| e.text.as_deref() == Some("1:02:03"))
        );
        assert_eq!(check_status(&rt, "activity-live"), spin);
        assert_eq!(rect(&rt, "editor").unwrap(), editor);
    }
}

#[test]
fn activity_batch_shows_repeated_steps_in_order_without_replaying_a_finished_call() {
    let (mut s, _rx) = fixture();
    s.receive(update(Some("a"), true));
    let mut t = Timeline::new("a".into(), "batch".into());
    s.receive(Event::Progress(Arc::new(t.clone())));
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    rt.poll = Some(activity_ui::poll);
    settle(&mut rt);
    for i in 1..=3 {
        t.observe(
            &json!({"type":"mcpToolCall","tool":"rewire_eval","id":i.to_string()}),
            true,
            i,
        );
    }
    progress(&mut rt, &t);
    for i in 1..=3 {
        for _ in 0..24 {
            rt.frame(1. / 60.);
        }
        assert!(
            rect(&rt, &format!("activity-title-batch-{i}")).is_some(),
            "skipped step {i}"
        );
    }
    for i in 4..=130 {
        t.observe(
            &json!({"type":"commandExecution","id":i.to_string()}),
            true,
            i,
        );
    }
    progress(&mut rt, &t);
    for _ in 0..24 {
        rt.frame(1. / 60.);
    }
    assert!(rect(&rt, "activity-title-batch-127").is_some());
    t.end(Status::Done, 1500);
    progress(&mut rt, &t);
    settle(&mut rt);
    assert!(rect(&rt, "activity-live").is_none());
    assert!(!rt.animating());
}

#[test]
fn activity_switching_sessions_drops_the_old_scroll_and_keeps_the_latest_step() {
    let (mut s, _rx) = fixture();
    s.receive(update(Some("a"), true));
    s.groups[1].local = true;
    let mut a = Timeline::new("a".into(), "first".into());
    let mut b = Timeline::new("b".into(), "other".into());
    b.observe(&json!({"type":"reasoning","id":"b"}), false, 100);
    s.receive(Event::Progress(Arc::new(a.clone())));
    s.receive(Event::Progress(Arc::new(b.clone())));
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    rt.poll = Some(activity_ui::poll);
    settle(&mut rt);
    for i in 1..=3 {
        a.observe(
            &json!({"id":i.to_string(),"type":"commandExecution"}),
            true,
            i,
        );
    }
    progress(&mut rt, &a);
    for _ in 0..16 {
        rt.frame(1. / 60.);
    }
    assert!(rect(&rt, "activity-title-first-1").is_some());
    rt.update(|s, _| s.select("b"));
    settle(&mut rt);
    assert!(rect(&rt, "activity-title-other-1").is_some());
    assert!(rect(&rt, "activity-viewport-first").is_none());
    rt.update(|s, _| s.select("a"));
    settle(&mut rt);
    assert!(rect(&rt, "activity-title-first-3").is_some());
    assert!(rect(&rt, "activity-viewport-other").is_none());
}
