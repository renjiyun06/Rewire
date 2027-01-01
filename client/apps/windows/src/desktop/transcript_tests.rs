use super::activity_tests::{press, rect, settle};
use crate::transcript::{Entry, Kind, Snapshot};
use rune::{Env, Key, KeyEvent, Runtime};
const ID: &str = "01a29999-1111-7777-9999-000000000099";
fn bound(thread: Option<&str>) -> Event {
    let mut page = update(Some("a"), true);
    if let Event::Chat(page, _, _) = &mut page {
        let v = page.view.as_mut().unwrap();
        v.local_thread_id = thread.map(str::to_owned);
        if thread.is_none() {
            v.binding.push_str("/break");
            v.can_start_context = false;
            v.turns.as_mut().unwrap()[0].context_after = true;
        }
    }
    page
}
fn sample(n: usize) -> Snapshot {
    Snapshot::Messages(
        (0..n)
            .map(|i| {
                Arc::new(Entry {
                    seq: i as u64,
                    at: MessageTime::from_seconds(1798105124 + i as i64 * 60),
                    kind: Kind::Commentary,
                    text: format!("第 {i} 条中间回复"),
                })
            })
            .collect(),
        None,
        false,
    )
}
fn drag(rt: &mut Runtime<Desktop>, dy: f32) {
    let [x, y, w, h] = rect(rt, "transcript-grip").unwrap();
    let (x, y) = (x + w / 2., y + h / 2.);
    rt.pointer_move(x, y);
    rt.pointer_down(x, y);
    rt.pointer_move(x, y + dy / 2.);
    rt.pointer_move(x, y + dy);
    rt.pointer_up(x, y + dy);
    settle(rt);
}
#[test]
fn native_drawer_gestures_keep_draft_and_live_strip() {
    for size in [(740., 535.), (940., 680.), (1440., 960.)] {
        let (mut s, rx) = fixture();
        s.receive(bound(Some(ID)));
        activity_tests::example(&mut s, "activity-bar");
        let mut rt = Runtime::new(s, view, size, Env::new(true, 1.));
        settle(&mut rt);
        let editor = rect(&rt, "editor").unwrap();
        let [x, y, w, h] = rect(&rt, "transcript-grip").unwrap();
        assert!(
            (x + w / 2. - editor[0] - editor[2] / 2.).abs() < 1.
                && y >= editor[1]
                && y + h <= editor[1] + editor[3]
        );
        press(&mut rt, "transcript-grip");
        assert!(rt.state.transcript.open, "press did not open");
        assert!(rect(&rt, "transcript-panel").is_some());
        let key = rt.state.transcript.generation;
        rt.update(move |s, _| s.receive(Event::Transcript(key, sample(88))));
        settle(&mut rt);
        let sheet = rect(&rt, "transcript-panel").unwrap();
        let strip = rect(&rt, "activity-live").unwrap();
        let scroll = rect(&rt, &format!("transcript-scroll-{key}")).unwrap();
        let field = rect(&rt, "field-area").unwrap();
        assert_eq!(editor, rect(&rt, "editor").unwrap());
        assert!(
            sheet[3] > 105.
                && scroll[3] > 52.
                && sheet[1] + sheet[3] <= strip[1] + 1.
                && strip[1] + strip[3] <= field[1]
        );
        assert!(rect(&rt, "trace-message-87").is_some());
        assert!(rect(&rt, "trace-earlier").is_none());
        press(&mut rt, "activity-toggle");
        assert!(rect(&rt, "activity-list-sample").is_some());
        assert!(rect(&rt, "transcript-panel").unwrap()[3] > 78.);
        assert!(rect(&rt, "editor").unwrap()[1] + editor[3] <= size.1);
        press(&mut rt, "activity-toggle");
        drag(&mut rt, 55.);
        assert!(!rt.state.transcript.open, "down drag did not close");
        drag(&mut rt, -55.);
        assert!(rt.state.transcript.open, "up drag did not open");
        rt.key(KeyEvent {
            key: Key::Escape,
            mods: Default::default(),
        });
        settle(&mut rt);
        assert!(!rt.state.transcript.open);
        assert_eq!(rt.state.draft.text, "继续查看这个会话");
        assert!(rx.try_recv().is_err());
    }
}
#[test]
fn history_survives_context_changes_but_not_session_changes_or_closing() {
    let (mut s, _) = fixture();
    s.receive(bound(Some(ID)));
    s.show_transcript(true);
    let old = s.transcript.generation;
    s.receive(Event::Transcript(old, sample(2)));
    s.receive(bound(None));
    assert!(s.transcript.open && s.transcript.snapshot.is_some());
    s.receive(bound(Some("01a29999-1122-7777-9999-000000000099")));
    assert_eq!(s.transcript.generation, old);
    assert!(s.transcript.snapshot.is_some());
    s.receive(update(Some("b"), true));
    assert!(!s.transcript.open && s.transcript.snapshot.is_none());
    s.show_transcript(true);
    let remote = s.transcript.generation;
    assert_ne!(remote, old);
    s.receive(Event::Transcript(old, sample(4)));
    assert!(s.transcript.snapshot.is_none());
    s.receive(Event::Transcript(remote, exchange()));
    assert!(s.transcript.open && s.transcript.snapshot.is_some());
    s.enter_settings();
    s.receive(Event::Transcript(remote, sample(3)));
    assert!(!s.transcript.open && s.transcript.snapshot.is_none());
}

fn messages(start: u64, count: u64) -> Snapshot {
    Snapshot::Messages(
        (start..start + count)
            .map(|seq| {
                Arc::new(Entry {
                    seq,
                    at: MessageTime::from_seconds(1798105124 + seq as i64),
                    kind: Kind::Commentary,
                    text: format!("进度消息 {seq}"),
                })
            })
            .collect(),
        (start > 1).then_some(start),
        false,
    )
}

#[test]
fn remote_activity_pages_and_timeline_reject_stale_reads() {
    let (mut s, _) = fixture();
    s.receive(update(Some("b"), true));
    s.show_transcript(true);
    let start = s.transcript.generation;
    s.receive(Event::Transcript(start, messages(61, 60)));
    let mut rt = Runtime::new(s, view, (940., 680.), Env::new(true, 1.));
    settle(&mut rt);
    let key = format!("transcript-scroll-{start}");
    let [x, _, w, _] = rect(&rt, &key).unwrap();
    assert!(rect(&rt, "trace-earlier").is_none() && rect(&rt, "trace-latest").is_none());
    rt.update({
        let key = key.clone();
        move |_, tx| tx.scroll_to_instant(key, 0., 0.)
    });
    settle(&mut rt);
    let earlier = rt.state.transcript.generation;
    assert_ne!(earlier, start);
    let y = rect(&rt, "trace-message-61").unwrap()[1];
    let jump = rect(&rt, "trace-latest").unwrap();
    assert!(
        (jump[0] + jump[2] / 2. - x - w / 2.).abs() < 2.,
        "{jump:?} {x} {w}"
    );
    rt.update(move |s, tx| {
        s.receive_directory(Event::Transcript(start, messages(121, 1)), tx);
        s.receive_directory(Event::Transcript(earlier, messages(1, 60)), tx);
    });
    settle(&mut rt);
    assert!(rect(&rt, "trace-message-1").is_some());
    assert!(rect(&rt, "trace-message-121").is_none());
    let moved = rect(&rt, "trace-message-61").unwrap()[1];
    assert!(
        (moved - y).abs() < 2.,
        "prepended page moved row from {y} to {moved}"
    );
    rt.update({
        let key = key.clone();
        move |_, tx| tx.scroll_to_bottom_instant(key)
    });
    settle(&mut rt);
    let latest = rt.state.transcript.generation;
    assert_ne!(latest, earlier);
    assert!(rect(&rt, "trace-latest").is_none());
    rt.update(move |s, _| s.receive(Event::Transcript(latest, messages(121, 2))));
    settle(&mut rt);
    let scroll = rect(&rt, &key).unwrap();
    let last = rect(&rt, "trace-message-122").unwrap();
    assert!(last[1] >= scroll[1] && last[1] + last[3] <= scroll[1] + scroll[3]);
    rt.update(move |_, tx| tx.scroll_to_instant(key, 0., 0.));
    settle(&mut rt);
    press(&mut rt, "trace-latest");
    assert!(rect(&rt, "trace-latest").is_none());
    press(&mut rt, "tab-journal");
    rt.update(move |s, _| {
        s.receive(Event::Transcript(latest, sample(3)));
        s.receive(Event::Transcript(s.transcript.generation, sample(4)));
        assert!(s.transcript.snapshot.is_none());
    });
}

fn journal_row(
    seq: u64,
    kind: &str,
    step: u64,
    run: &str,
    status: &str,
    name: &str,
    ms: Option<u64>,
) -> Arc<crate::transcript::Record> {
    let row = serde_json::from_value(serde_json::json!({
        "seq":seq,"at":1798105124000_u64+seq*1000,"kind":kind,"status":status,"call":ID,
        "run":run,"text":name,"details":{"step":step,"durationMs":ms}
    }))
    .unwrap();
    Arc::new(crate::transcript::Record::new(Arc::new(row)))
}

#[test]
fn native_timeline_pairs_overlapping_tools_and_keeps_errors_and_runs_separate() {
    let (mut s, _) = fixture();
    s.receive(update(Some("b"), true));
    s.show_transcript(true);
    let mut rt = Runtime::new(s, view, (940., 830.), Env::new(true, 1.));
    settle(&mut rt);
    press(&mut rt, "tab-journal");
    let generation = rt.state.transcript.generation;
    let rows = vec![
        journal_row(1, "tool", 1, "a", "running", "核对 · 开始", None),
        journal_row(2, "tool", 2, "a", "running", "读取 · 开始", None),
        journal_row(3, "tool", 2, "a", "done", "读取 · 完成 · 20 ms", Some(20)),
        journal_row(4, "tool", 1, "a", "done", "核对 · 完成 · 30 ms", Some(30)),
        journal_row(5, "tool", 3, "a", "failed", "读取 · 失败", Some(110)),
        journal_row(6, "tool", 4, "a", "done", "导出", Some(50)),
        journal_row(7, "tool", 1, "b", "done", "检查", Some(200)),
        journal_row(8, "command", 2, "b", "running", "执行命令 · 开始", None),
    ];
    rt.update(move |s, _| {
        s.receive(Event::Transcript(
            generation,
            Snapshot::Journal(rows, false),
        ))
    });
    settle(&mut rt);
    for key in [
        "journal-batch-1",
        "journal-5",
        "journal-6",
        "journal-7",
        "journal-live-8",
    ] {
        assert!(rect(&rt, key).is_some(), "{key}");
    }
    assert!(rect(&rt, "journal-2").is_none());
    let labels = rt
        .elements()
        .into_iter()
        .filter_map(|e| e.text.clone())
        .collect::<Vec<_>>();
    for expected in ["调用工具", "2 次", "50 ms", "失败", "进行中"] {
        assert!(labels.iter().any(|s| s == expected), "{expected}");
    }
    press(&mut rt, "journal-batch-1");
    assert!(rect(&rt, "journal-2").is_some());
    assert!(rect(&rt, "journal-3").is_none() && rect(&rt, "journal-4").is_none());
    press(&mut rt, "journal-1");
    assert!(rect(&rt, "journal-event-1").is_some() && rect(&rt, "journal-event-4").is_some());
    assert!(rect(&rt, "journal-event-3").is_none());
    let k = format!("transcript-scroll-{generation}");
    rt.update(move |_, tx| tx.scroll_to_bottom_instant(k));
    settle(&mut rt);
    let done = journal_row(
        9,
        "command",
        2,
        "b",
        "done",
        "执行命令 · 完成 · 1234 ms",
        Some(1234),
    );
    rt.update(move |s, _| {
        s.receive(Event::Transcript(
            s.transcript.generation,
            Snapshot::Journal(vec![done], false),
        ))
    });
    settle(&mut rt);
    assert!(rect(&rt, "journal-live-8").is_none() && rect(&rt, "journal-9").is_none());
    assert!(rect(&rt, "journal-event-4").is_some());
}

#[test]
fn timeline_prepend_pairs_the_previous_start_without_losing_the_reader() {
    let (mut s, _) = fixture();
    s.receive(update(Some("b"), true));
    s.show_transcript(true);
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    settle(&mut rt);
    press(&mut rt, "tab-journal");
    let generation = rt.state.transcript.generation;
    let rows = (62..=121)
        .map(|n| {
            journal_row(
                n,
                if n % 2 == 0 { "tool" } else { "read" },
                n,
                "r",
                "done",
                "核对",
                Some(20),
            )
        })
        .collect();
    rt.update(move |s, _| {
        s.receive(Event::Transcript(
            generation,
            Snapshot::Journal(rows, false),
        ))
    });
    settle(&mut rt);
    let key = format!("transcript-scroll-{generation}");
    rt.update({
        let key = key.clone();
        move |_, tx| tx.scroll_to_instant(key, 0., 0.)
    });
    settle(&mut rt);
    let y = rect(&rt, "journal-63").unwrap()[1];
    assert!(rect(&rt, "trace-latest").is_some());
    let mut prior: Vec<_> = (2..=60)
        .map(|n| {
            journal_row(
                n,
                if n % 2 == 0 { "read" } else { "search" },
                n,
                "r",
                "done",
                "搜索",
                Some(13),
            )
        })
        .collect();
    prior.push(journal_row(
        61,
        "tool",
        62,
        "r",
        "running",
        "核对 · 开始",
        None,
    ));
    rt.update(move |s, tx| {
        s.receive_directory(
            Event::Transcript(s.transcript.generation, Snapshot::Journal(prior, false)),
            tx,
        )
    });
    settle(&mut rt);
    assert!(rect(&rt, "journal-61").is_some() && rect(&rt, "journal-62").is_none());
    assert!((y - rect(&rt, "journal-63").unwrap()[1]).abs() < 2.);
    rt.update(move |_, tx| tx.scroll_to_bottom_instant(key));
    settle(&mut rt);
    assert!(rect(&rt, "trace-latest").is_none());
    let next = journal_row(122, "command", 122, "r", "running", "检查", None);
    rt.update(move |s, _| {
        s.receive(Event::Transcript(
            s.transcript.generation,
            Snapshot::Journal(vec![next], false),
        ))
    });
    settle(&mut rt);
    assert!(rect(&rt, "journal-live-122").is_some());
}

fn queued_local() -> Event {
    let mut event = bound(Some(ID));
    if let Event::Chat(page, _, _) = &mut event {
        let v = page.view.as_mut().unwrap();
        let t = &mut v.turns.as_mut().unwrap()[0];
        t.id = ID.into();
        t.question = "你好".into();
        t.answer = "主聊天保存的结果".into();
        v.control = Some(serde_json::from_value(serde_json::json!({
            "version":"one","paused":false,"busy":true,"online":true,"supported":true,
            "currentCall":{"id":"A","summary":"重新核对","state":"running","source":"网页对话","async":false,"selector":"replyTo:","at":1},
            "waitingCalls":[
                {"id":"B","summary":"合并","state":"queued","source":"本机","async":false,"selector":"replyTo:","at":2},
                {"id":"C","summary":"汇总","state":"queued","source":"本机","async":false,"selector":"replyTo:","at":3}
            ]
        })).unwrap());
    }
    event
}

fn exchange() -> Snapshot {
    let records = [
        (Kind::Input, format!("Rewire call: {ID}")),
        (Kind::Commentary, "我在核对。".into()),
        (Kind::Reply, "核对完成。".into()),
    ];
    Snapshot::Messages(
        records
            .into_iter()
            .enumerate()
            .map(|(i, (kind, text))| {
                Arc::new(Entry {
                    seq: i as u64,
                    kind,
                    text,
                    at: MessageTime::from_seconds(1798105124 + i as i64 * 60),
                })
            })
            .collect(),
        None,
        false,
    )
}

#[test]
fn activity_reads_like_chat_without_phase_labels_or_duplicate_answers() {
    let (mut s, _) = fixture();
    s.receive(queued_local());
    s.show_transcript(true);
    s.receive(Event::Transcript(s.transcript.generation, exchange()));
    let mut rt = Runtime::new(s, view, (940., 680.), Env::new(true, 1.5));
    settle(&mut rt);
    let items = rt.elements();
    for i in 0..3 {
        let msg = rect(&rt, &format!("trace-message-{i}")).unwrap();
        let time = rect(&rt, &format!("trace-message-{i}-time")).unwrap();
        assert!(time[1] > msg[1] + msg[3]);
    }
    let content: Vec<_> = items.iter().filter_map(|e| e.text.as_deref()).collect();
    let index = |value: &str| {
        content
            .iter()
            .position(|t| *t == value)
            .unwrap_or_else(|| panic!("Missing {value} in {content:?}"))
    };
    assert!(index(&format!("收到请求 {ID}")) < index("我在核对。"));
    assert!(index("我在核对。") < index("核对完成。"));
    for unused in ["中间回复", "最终回复", "交回会话的结果", "上下文记录"] {
        assert!(!content.contains(&unused));
    }
    assert_eq!(
        content
            .iter()
            .filter(|text| **text == "主聊天保存的结果")
            .count(),
        1
    );
    assert_eq!(
        content.iter().filter(|text| text.contains("你好")).count(),
        1
    );
    assert!(content.contains(&"你好"));
}

#[test]
fn chat_and_non_chat_notifications_show_only_their_request_ids() {
    use crate::wire::Call;
    const OTHER: &str = "01a29999-1111-7777-9999-000000000088";
    let notice = |id: &str, seq: u64| {
        let call = Call {
            id: id.into(),
            thread: Some("existing-thread".into()),
            agent: "local".into(),
            protocol: "object-v1".into(),
        };
        let text = call.notification();
        assert_eq!(text, format!("Rewire call: {id}"));
        Arc::new(Entry {
            seq,
            at: MessageTime::default(),
            kind: Kind::Input,
            text,
        })
    };
    let (mut s, _) = fixture();
    s.receive(queued_local());
    assert_eq!(s.turns[0].id, ID);
    assert_eq!(s.turns[0].question, "你好");
    s.show_transcript(true);
    let snapshot = Snapshot::Messages(
        vec![
            notice(ID, 0),
            notice(OTHER, 1),
            Arc::new(Entry {
                seq: 2,
                at: MessageTime::default(),
                kind: Kind::Input,
                text: "继续".into(),
            }),
        ],
        None,
        false,
    );
    s.receive(Event::Transcript(s.transcript.generation, snapshot));
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
    for matched in [true, false] {
        if !matched {
            rt.update(|s, _| s.turns.clear());
        }
        settle(&mut rt);
        let items = rt.elements();
        let texts: Vec<_> = items.iter().filter_map(|e| e.text.as_deref()).collect();
        let requests: Vec<_> = texts
            .iter()
            .copied()
            .filter(|text| text.starts_with("收到"))
            .collect();
        assert_eq!(
            requests,
            [format!("收到请求 {ID}"), format!("收到请求 {OTHER}")]
        );
        assert!(texts.contains(&"继续"));
        for (i, id) in [ID, OTHER].iter().enumerate() {
            let key = format!("trace-message-{i}");
            let row = items
                .iter()
                .find(|e| e.key.as_deref() == Some(key.as_str()))
                .unwrap();
            assert_eq!(row.help, Some(format!("Rewire call: {id}")));
        }
    }
}

#[test]
fn empty_queue_matches_activity_and_yields_to_either_kind_of_call() {
    const EMPTY: &str = "没有正在处理或排队的调用。";
    for (size, scale) in [((740., 535.), 1.), ((940., 680.), 1.5), ((1440., 960.), 2.)] {
        let (mut s, _rx) = fixture();
        s.receive(queued_local());
        s.turns.clear();
        s.bind_transcript();
        s.show_transcript(true);
        s.receive(Event::Transcript(s.transcript.generation, sample(0)));
        let mut rt = Runtime::new(s, view, size, Env::new(true, scale));
        settle(&mut rt);
        let center = |rt: &Runtime<Desktop>, text: &str| {
            rt.elements()
                .iter()
                .find(|e| e.text.as_deref() == Some(text))
                .map(|e| {
                    let [x, y, w, h] = e.rect;
                    (x + w / 2., y + h / 2.)
                })
        };
        let activity = center(&rt, "还没有活动消息，新调用会显示在这里。").unwrap();
        press(&mut rt, "tab-queue");
        for (current, waiting, paused) in [
            (false, false, false),
            (true, false, false),
            (false, true, true),
            (false, false, true),
        ] {
            rt.update(move |s, _| {
                let mut event = queued_local();
                if let Event::Chat(page, _, _) = &mut event {
                    let c = page.view.as_mut().unwrap().control.as_mut().unwrap();
                    c.paused = paused;
                    c.busy = current || waiting;
                    if !current {
                        c.current_call = None;
                    }
                    if !waiting {
                        c.waiting_calls.clear();
                    }
                }
                s.receive(event);
            });
            settle(&mut rt);
            assert_eq!(rect(&rt, "call-A").is_some(), current);
            assert_eq!(rect(&rt, "call-B").is_some(), waiting);
            assert_eq!(rect(&rt, "queue-count").is_some(), waiting);
            if current || waiting {
                assert!(center(&rt, EMPTY).is_none());
            } else {
                let (x, y) = center(&rt, EMPTY).unwrap();
                assert!((x - activity.0).abs() < 1. && (y - activity.1).abs() < 1.);
                assert!(center(&rt, "暂无当前调用").is_none());
                assert!(center(&rt, "没有排队的调用").is_none());
            }
        }
    }
}

#[test]
fn switching_drawer_tabs_keeps_editor_in_place_and_rejects_late_activity() {
    for (size, scale) in [((740., 535.), 1.), ((940., 680.), 1.5), ((1440., 960.), 2.)] {
        let (mut s, rx) = fixture();
        s.receive(queued_local());
        s.draft = TextEdit::new("尚未发出的草稿");
        let mut rt = Runtime::new(s, view, size, Env::new(true, scale));
        settle(&mut rt);
        let editor = rect(&rt, "editor").unwrap();
        assert!(rect(&rt, "queue-list").is_none() && rect(&rt, "call-A").is_none());
        drag(&mut rt, -48.);
        let generation = rt.state.transcript.generation;
        rt.update(move |s, _| s.receive(Event::Transcript(generation, exchange())));
        settle(&mut rt);
        assert!(rect(&rt, "trace-message-2").is_some());
        assert!(
            rt.elements()
                .iter()
                .any(|e| e.key.as_deref() == Some("queue-count") && e.text.as_deref() == Some("2"))
        );
        assert!(rect(&rt, "tab-journal").is_some());
        assert!(rt.elements().iter().all(|e| {
            e.help.as_deref() != Some(ID)
                && e.text
                    .as_deref()
                    .is_none_or(|t| !t.starts_with("Codex ·") && t != &ID[..8])
        }));
        let drawer = rect(&rt, "transcript-panel").unwrap();
        press(&mut rt, "tab-queue");
        assert_eq!(editor, rect(&rt, "editor").unwrap());
        assert_eq!(drawer, rect(&rt, "transcript-panel").unwrap());
        assert!(rect(&rt, "trace-message-2").is_none());
        let queue = rect(&rt, "queue-a").unwrap();
        assert!(queue[1] > drawer[1] && queue[1] + queue[3] <= drawer[1] + drawer[3] + 1.);
        assert!(rect(&rt, "call-A").unwrap()[1] < rect(&rt, "call-B").unwrap()[1]);
        assert!(rect(&rt, "call-B").unwrap()[1] < rect(&rt, "call-C").unwrap()[1]);
        rt.update(move |s, _| {
            s.receive(Event::Transcript(generation, sample(6)));
            let mut refresh = queued_local();
            if let Event::Chat(page, _, _) = &mut refresh {
                page.view
                    .as_mut()
                    .unwrap()
                    .control
                    .as_mut()
                    .unwrap()
                    .waiting_calls
                    .clear();
            }
            s.receive(refresh);
        });
        settle(&mut rt);
        assert!(rt.state.transcript.snapshot.is_none());
        assert!(rect(&rt, "queue-count").is_none() && rect(&rt, "call-B").is_none());
        assert!(rect(&rt, "call-A").is_some());
        press(&mut rt, "tab-activity");
        let current = rt.state.transcript.generation;
        assert_ne!(generation, current);
        rt.update(move |s, _| {
            s.receive(Event::Transcript(generation, sample(6)));
            assert!(s.transcript.snapshot.is_none());
            s.receive(Event::Transcript(current, exchange()));
        });
        settle(&mut rt);
        assert!(rect(&rt, "trace-message-2").is_some() && rect(&rt, "call-A").is_none());
        assert_eq!(rt.state.draft.text, "尚未发出的草稿");
        assert!(rx.try_recv().is_err());
    }
}

#[test]
fn message_times_follow_each_body_across_midnight_and_stay_outside_the_bubble() {
    use chrono::{Local, TimeZone};
    use serde_json::json;
    let sent = Local
        .with_ymd_and_hms(2026, 12, 31, 23, 59, 55)
        .single()
        .unwrap()
        .timestamp();
    let turn = json!({"id":"sample","question":"好","answer":"已完成。","state":"completed","at":sent,"answeredAt":sent+70});
    for (size, scale) in [((740., 535.), 1.), ((940., 680.), 1.5), ((1440., 960.), 2.)] {
        let (mut s, _rx) = fixture();
        s.receive(update(Some("a"), true));
        s.turns = vec![serde_json::from_value(turn.clone()).unwrap()];
        let mut rt = Runtime::new(s, view, size, Env::new(true, scale));
        settle(&mut rt);
        for (key, expected, right) in [
            ("ask-0", "2026-12-31 23:59", true),
            ("reply-0", "2027-01-01 00:01", false),
        ] {
            let stamp = format!("{key}-time");
            let body = rect(&rt, key).unwrap();
            let date = rect(&rt, &stamp).unwrap();
            assert!(
                (date[1] - body[1] - body[3] - SPACE_XS).abs() < 1.1,
                "{key} {date:?} vs {body:?}"
            );
            let offset = if right {
                body[0] + body[2] - date[0] - date[2]
            } else {
                body[0] - date[0]
            };
            assert!(offset.abs() < 1.1, "{key} {date:?} vs {body:?}");
            assert!(
                rt.elements()
                    .iter()
                    .any(|e| e.key.as_deref() == Some(stamp.as_str())
                        && e.text.as_deref() == Some(expected))
            );
        }
        let time = rect(&rt, "ask-0-time").unwrap();
        assert!(time[1] + time[3] < rect(&rt, "reply-0").unwrap()[1]);
        rt.update(|s, _| {
            s.turns[0].answer.clear();
            s.turns[0].state = "running".into();
        });
        settle(&mut rt);
        assert!(rect(&rt, "ask-0-time").is_some() && rect(&rt, "reply-0-time").is_none());
        rt.update(|s, _| {
            s.turns[0].answer = "已取消。".into();
            s.turns[0].state = "cancelled".into();
            s.turns[0].answered_at = MessageTime::default();
        });
        settle(&mut rt);
        assert!(rect(&rt, "reply-0").is_none() && rect(&rt, "reply-0-time").is_none());
        assert!(
            rt.elements()
                .iter()
                .any(|e| e.key.as_deref() == Some("ask-0-time")
                    && e.text.as_deref() == Some("2026-12-31 23:59 · 已取消"))
        );
    }
}

// The same saved answer must render on a fresh bind without rewriting the turn.
#[test]
fn markdown_walk_plan_is_structured_read_only_and_keeps_its_timestamp() {
    let source = "# 周末散步计划\n\n**周六早上 8 点**，在老桥旁的面包店集合。沿河走到植物园，看看第一批睡莲开了没有。\n\n## 随身清单\n\n- [ ] 水壶\n- [ ] 遮阳帽\n- [x] 一本用来夹落叶的笔记本\n\n> 如果下雨，就留在面包店，挑个靠窗的位置看雨。";
    for (size, scale) in [((740., 535.), 1.), ((940., 680.), 1.5), ((1440., 960.), 2.)] {
        let (mut s, _rx) = fixture();
        s.receive(update(Some("a"), true));
        let t = &mut s.turns[0];
        t.question = "# 保留 **原文**".into();
        t.answer = source.into();
        t.answered_at = MessageTime::from_seconds(1798105124);
        let mut rt = Runtime::new(s, view, size, Env::new(true, scale));
        settle(&mut rt);
        let nodes = rt.elements();
        let el = |needle: &str| {
            nodes
                .iter()
                .find(|e| e.text.as_deref().is_some_and(|t| t.starts_with(needle)))
                .unwrap_or_else(|| {
                    panic!(
                        "missing {needle}: {:?}",
                        nodes
                            .iter()
                            .filter_map(|e| e.text.as_deref())
                            .collect::<Vec<_>>()
                    )
                })
        };
        let header = el("周末散步计划").rect;
        let sub = el("随身清单").rect;
        let first = el("水壶").rect;
        let last = el("一本用来夹落叶的笔记本").rect;
        let quote = el("如果下雨").rect;
        let answer = rect(&rt, "reply-0").unwrap();
        assert!(
            header[3] > sub[3] && sub[3] > first[3],
            "{header:?} {sub:?} {first:?}"
        );
        assert!(el("周六早上 8 点，在老桥旁").rect[1] < sub[1]);
        assert!(first[0] > header[0] && first[1] < el("遮阳帽").rect[1] && last[1] < quote[1]);
        assert!(
            quote[0] > header[0] && quote[1] + quote[3] <= rect(&rt, "reply-0-time").unwrap()[1]
        );
        assert!(el("# 保留 **原文**").rect[1] < answer[1]);
        let boxes: Vec<_> = nodes
            .iter()
            .filter(|e| e.path.contains("reply-0/") && e.path.ends_with("/control"))
            .collect();
        assert_eq!(
            boxes.len(),
            3,
            "{:?}",
            nodes
                .iter()
                .filter(|e| e.path.contains("reply-0/"))
                .map(|e| e.path.as_str())
                .collect::<Vec<_>>()
        );
        for b in boxes {
            let [x, y, w, h] = b.rect;
            rt.pointer_down(x + w / 2., y + h / 2.);
            rt.pointer_up(x + w / 2., y + h / 2.);
        }
        settle(&mut rt);
        assert_eq!(rt.state.turns[0].answer, source);
        assert_eq!(rt.state.turns[0].question, "# 保留 **原文**");
    }
}

#[test]
fn markdown_handles_tables_code_and_links_and_keeps_diagnostics_literal() {
    let (mut s, _rx) = fixture();
    s.receive(update(Some("a"), true));
    s.turns[0].answer = format!(
        "| 物品 | 数量 |\n| --- | ---: |\n| 纸笔 | 2 |\n\n[说明](https://example.org/plan) [本机](file:///secret)\n\n```text\n# **原样**\n{}\n```",
        "abc".repeat(100)
    );
    let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.25));
    settle(&mut rt);
    let nodes = rt.elements();
    let cells: Vec<_> = nodes.iter().filter_map(|e| e.text.as_deref()).collect();
    assert!(
        ["物品", "数量", "纸笔"].iter().all(|t| cells.contains(t)),
        "{cells:?}"
    );
    assert!(cells.iter().any(|t| t.contains("# **原样**")), "{cells:?}");
    assert_eq!(
        nodes
            .iter()
            .filter(|e| e.role == "link" && e.path.contains("reply-0/"))
            .count(),
        1
    );
    let answer = rect(&rt, "reply-0").unwrap();
    assert!(answer[0] + answer[2] <= 740.);
    rt.update(|s, _| {
        s.turns[0].answer = "# 错误 **保留**".into();
        s.turns[0].state = "failed".into();
    });
    settle(&mut rt);
    assert!(
        rt.elements()
            .iter()
            .any(|e| e.text.as_deref() == Some("# 错误 **保留**"))
    );
}

#[test]
fn markdown_activity_and_replies_share_rendering_but_input_is_literal() {
    let (mut s, _rx) = fixture();
    s.receive(queued_local());
    s.show_transcript(true);
    let rows = [
        (Kind::Input, "**输入**"),
        (Kind::Commentary, "**过程**"),
        (Kind::Reply, "## 完成"),
    ]
    .into_iter()
    .enumerate()
    .map(|(i, (kind, text))| {
        Arc::new(Entry {
            seq: i as u64,
            kind,
            text: text.into(),
            at: MessageTime::from_seconds(1798105124),
        })
    })
    .collect();
    s.receive(Event::Transcript(
        s.transcript.generation,
        Snapshot::Messages(rows, None, false),
    ));
    let mut rt = Runtime::new(s, view, (940., 680.), Env::new(true, 1.5));
    settle(&mut rt);
    let nodes = rt.elements();
    for (index, expected) in ["**输入**", "过程", "完成"].iter().enumerate() {
        let key = format!("trace-message-{index}");
        assert!(
            nodes
                .iter()
                .any(|e| e.path.contains(&key) && e.text.as_deref() == Some(expected))
        );
        let content = rect(&rt, &key).unwrap();
        assert!(rect(&rt, &format!("{key}-time")).unwrap()[1] > content[1] + content[3]);
    }
}
