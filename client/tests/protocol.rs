//! Run against loopback HTTP and a real, isolated stdio child. No model calls.
#![allow(dead_code)]
use rewire_core::{activity, codex, config, execution, worker};
mod wire {
    pub use rewire_core::wire::*;
    pub fn local(addr: std::net::SocketAddr) -> Wire {
        Wire::at("LocalProbe", &addr.to_string())
    }
}
#[cfg(windows)]
use rewire_core::{guide, message_time};
#[cfg(windows)]
#[path = "../apps/windows/src/host_label.rs"]
mod host_label;
#[cfg(windows)]
#[path = "../apps/windows/src/replies.rs"]
mod replies;
#[cfg(windows)]
#[path = "../apps/windows/src/transcript.rs"]
mod transcript;
#[cfg(windows)]
#[path = "../apps/windows/src/usage.rs"]
mod usage;
#[cfg(windows)]
mod agent {
    include!("../apps/windows/src/agent.rs");
    impl Control {
        pub fn start_panel_fixture(
            self: &std::sync::Arc<Self>,
            wire: Wire,
            rx: std::sync::mpsc::Receiver<Action>,
            notify: Notify,
        ) -> std::thread::JoinHandle<()> {
            // Start with an already registered node. A successful owner sign-in
            // must initiate the first browse even without a new registration.
            *self.connection.lock().unwrap() = Some(wire);
            assert!(!self.authorized());
            #[cfg(feature = "desktop")]
            assert!(self.media_client().is_none());
            self.panel_access(true);
            let panel = self.clone();
            std::thread::spawn(move || panel.panel(rx, notify))
        }
        pub fn stop_fixture(&self) {
            self.worker.request_stop();
        }
    }
}
use anyhow::{Result, ensure};
use serde_json::{Value, json};
use std::{
    io::{BufRead, BufReader, Read, Write},
    net::TcpListener,
    process::Command,
    sync::atomic::AtomicBool,
};

fn receive(listener: &TcpListener, path: &str) -> Result<(std::net::TcpStream, Value)> {
    let (stream, _) = listener.accept()?;
    stream.set_nonblocking(false)?;
    stream.set_read_timeout(Some(std::time::Duration::from_secs(5)))?;
    let mut reader = BufReader::new(&stream);
    let mut line = String::new();
    reader.read_line(&mut line)?;
    assert!(line.starts_with(&format!("POST {path} ")));
    let mut len = 0;
    loop {
        line.clear();
        ensure!(reader.read_line(&mut line)? > 0, "short header");
        if line.trim().is_empty() {
            break;
        }
        if let Some(s) = line.to_lowercase().strip_prefix("content-length:") {
            len = s.trim().parse::<usize>()?;
        }
    }
    let mut bytes = vec![0; len];
    reader.read_exact(&mut bytes)?;
    let r: Value = serde_json::from_slice(&bytes)?;
    Ok((stream, r))
}

fn respond(mut stream: std::net::TcpStream, body: String) -> Result<()> {
    write!(
        stream,
        "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",
        body.len()
    )?;
    Ok(())
}

#[cfg(windows)]
#[test]
fn remote_activity_retries_from_the_last_confirmed_timeline_event() -> Result<()> {
    use wire::history::{History, View};
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let client = wire::local(listener.local_addr()?);
    let relay = std::thread::spawn(move || -> Result<()> {
        for (after, seq) in [(0, 91), (91, 0), (91, 754)] {
            let (stream, request) = receive(&listener, "/agent")?;
            assert_eq!(request["op"], "journal-read");
            assert_eq!(request["id"], "remote");
            assert_eq!(request["projection"], "activity");
            assert_eq!(request["after"], after);
            assert!(request.get("thread").is_none());
            if seq == 0 {
                respond(stream, json!({"ok":false,"reason":"register"}).to_string())?;
                continue;
            }
            let page = json!({"id":"remote","ok":true,"projection":"activity",
                "more":false,"pending":false,"rows":[{"seq":seq,"kind":"note",
                "text":"原样保留","call":"c","at":123000,"status":"done"}]});
            respond(stream, page.to_string())?;
        }
        Ok(())
    });
    let mut history = History::new("remote".into(), View::Activity, 0);
    assert!(history.poll(&client)?);
    assert!(history.poll(&client).is_err());
    assert_eq!(history.rows().len(), 1);
    assert!(history.poll(&client)?);
    assert_eq!(history.rows().iter().map(|r| r.seq).collect::<Vec<_>>(), [91, 754]);
    relay.join().unwrap()
}

#[cfg(windows)]
#[test]
fn voice_calls_wait_for_slow_block_and_commit_once() -> Result<()> {
    use wire::{Delivery, MediaBytes, Message, Outgoing, Target};
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let client = wire::local(listener.local_addr()?);
    let mut audio = vec![0_u8; 66 * 32_000 + 44];
    audio[..44].copy_from_slice(
        b"RIFF....WAVEfmt \x10\0\0\0\x01\0\x01\0\x80\x3e\0\0\0\x7d\0\0\x02\0\x10\0data....",
    );
    let size = audio.len() as u32;
    audio[4..8].copy_from_slice(&(size - 8).to_le_bytes());
    audio[40..44].copy_from_slice(&(size - 44).to_le_bytes());
    let msg = Message {
        request: "same-request-across-blocks".into(),
        binding: "local/s1".into(),
        text: String::new(),
        parts: vec![Outgoing::Voice {
            name: "voice.wav".into(),
            data: MediaBytes(audio.clone().into()),
        }],
    };
    let mock = std::thread::spawn(move || -> Result<()> {
        let mut joined = Vec::new();
        while joined.len() < audio.len() {
            let (stream, r) = receive(&listener, "/agent")?;
            assert_eq!(r["op"], "voice-block");
            assert_eq!(r["request"], "same-request-across-blocks");
            assert_eq!(r["position"], 1);
            assert_eq!(r["offset"], joined.len());
            assert_eq!(r["size"], audio.len());
            if joined.is_empty() {
                // Cross the historical eight-second request deadline.
                std::thread::sleep(std::time::Duration::from_millis(8500));
            }
            joined.extend(
                rune_base64::STANDARD
                    .decode(r["data"].as_str().unwrap())
                    .unwrap(),
            );
            respond(stream, json!({"ok":true, "next":joined.len()}).to_string())?;
        }
        assert_eq!(joined, audio);
        let (stream, r) = receive(&listener, "/agent")?;
        assert_eq!(r["op"], "browse");
        assert_eq!(r["message"]["request"], "same-request-across-blocks");
        assert_eq!(r["message"]["parts"][0]["upload"], true);
        assert!(r["message"]["parts"][0].get("data").is_none());
        respond(stream, json!({"ok":true,"groups":[{"agent":"LocalProbe","local":true,"ready":true,
            "sessions":[{"id":"s1","name":"main","main":true,"pending":true}]}],
            "view":{"id":"s1","binding":"local/s1","pending":true,"stored":true,"revision":"r1","turns":[]}}).to_string())
    });
    let mut stages = Vec::new();
    client.page(Target::Session("s1"), "", Some(&msg), None, |stage| {
        stages.push(stage)
    })?;
    mock.join().unwrap()?;
    assert_eq!(
        stages,
        vec![
            Delivery::Uploading(Some(37)),
            Delivery::Uploading(Some(74)),
            Delivery::Confirming
        ]
    );
    Ok(())
}

#[cfg(windows)]
#[test]
fn failed_voice_calls_report_http_status_and_do_not_commit() -> Result<()> {
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let client = wire::local(listener.local_addr()?);
    let mock = std::thread::spawn(move || -> Result<()> {
        let (mut stream, r) = receive(&listener, "/agent")?;
        assert_eq!(r["op"], "voice-block");
        write!(
            stream,
            "HTTP/1.1 503 Service Unavailable\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
        )?;
        Ok(())
    });
    let msg = wire::Message {
        request: "failed-request-test".into(),
        binding: "local/s1".into(),
        text: String::new(),
        parts: vec![wire::Outgoing::Voice {
            name: "voice.wav".into(),
            data: wire::MediaBytes(vec![0; 800_000].into()),
        }],
    };
    let error = client
        .page(wire::Target::Session("s1"), "", Some(&msg), None, |_| {
            panic!("no acknowledgement")
        })
        .unwrap_err();
    mock.join().unwrap()?;
    assert!(error.to_string().contains("HTTP 503"), "{error}");
    Ok(())
}

#[test]
fn pin_requests_check_both_directory_and_receipt() -> Result<()> {
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let viewer = wire::local(listener.local_addr()?);
    let mut groups: [wire::Group; 1] = serde_json::from_value(json!([{
        "agent":"Other", "local":false,"ready":false,
        "sessions":[
            {"id":"main","name":"主会话","main":true,"pending":true,"pinBinding":"m","archiveBinding":"a"},
            {"id":"s","name":"项目","main":false,"pending":true,"paused":true,"waiting":2,
             "pinBinding":"s/p0","pinOrder":0},
            {"id":"old","name":"旧版本","main":false,"pending":false}],
        "archivedSessions":[{"id":"a","name":"归档","main":false,"pending":false,
            "archivedAt":1,"pinBinding":"a/p0"}]
    }]))?;
    let row = |id| wire::locate(&groups, id).unwrap().1.pin_request();
    assert!(row("a").is_none() && row("old").is_none());
    let main = row("main").unwrap();
    assert!(main.pin && main.id == "main" && groups[0].sessions[0].archive_request().is_none());
    main.check(&groups)?;
    let pin = row("s").unwrap();
    assert!(pin.pin);
    pin.check(&groups)?;
    let mock = std::thread::spawn(move || -> Result<()> {
        for (op, binding, body) in [
            (
                "pin",
                "s/p0",
                json!({"ok":true,"id":"s","pinOrder":2,"pinBinding":"s/p1"}),
            ),
            (
                "unpin",
                "s/p1",
                json!({"ok":true,"id":"s","pinOrder":0,"pinBinding":"s/p2"}),
            ),
            (
                "unpin",
                "s/p1",
                json!({"ok":true,"id":"x","pinOrder":0,"pinBinding":"s/p2"}),
            ),
            (
                "unpin",
                "s/p1",
                json!({"ok":true,"id":"s","pinOrder":0,"pinBinding":"s/p1"}),
            ),
            (
                "unpin",
                "s/p1",
                json!({"ok":true,"id":"s","pinOrder":2,"pinBinding":"s/p2"}),
            ),
            (
                "unpin",
                "s/p1",
                json!({"ok":true,"id":"s","pinBinding":"s/p2"}),
            ),
            ("unpin", "s/p1", json!({"ok":false,"reason":"stale-pin"})),
        ] {
            let (socket, r) = receive(&listener, "/agent")?;
            assert_eq!(
                r,
                json!({"agent":"LocalProbe","instance":r["instance"],
                "op":op,"id":"s","binding":binding})
            );
            respond(socket, body.to_string())?;
        }
        Ok(())
    });
    viewer.set_pinned(&pin)?;
    groups[0].sessions[1].pin_order = 2;
    groups[0].sessions[1].pin_binding = "s/p1".into();
    assert!(pin.check(&groups).is_err());
    let undo = groups[0].sessions[1].pin_request().unwrap();
    assert!(!undo.pin);
    undo.check(&groups)?;
    viewer.set_pinned(&undo)?;
    for _ in 0..5 {
        assert!(viewer.set_pinned(&undo).is_err());
    }
    mock.join().unwrap()
}

#[test]
fn archive_requests_check_both_directory_and_receipt() -> Result<()> {
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let viewer = wire::local(listener.local_addr()?);
    let group: wire::Group = serde_json::from_value(json!({
        "agent":"Other", "local":false,"ready":false,
        "sessions":[{"id":"main","name":"主会话","main":true,"pending":false,"archiveBinding":"m"}],
        "archivedSessions":[{"id":"s","name":"项目","main":false,"pending":false,
            "archivedAt":42,"archiveBinding":"s/1"}]
    }))?;
    assert!(group.sessions[0].archive_request().is_none());
    let groups = [group];
    let undo = wire::locate(&groups, "s")
        .unwrap()
        .1
        .archive_request()
        .unwrap();
    assert!(!undo.archive);
    undo.check(&groups)?;
    let mock = std::thread::spawn(move || -> Result<()> {
        for body in [
            json!({"ok":true,"id":"s","archivedAt":null,"archiveBinding":"s/2"}),
            json!({"ok":true,"id":"x","archivedAt":null,"archiveBinding":"s/2"}),
            json!({"ok":true,"id":"s","archivedAt":null,"archiveBinding":"s/1"}),
            json!({"ok":true,"id":"s","archivedAt":42,"archiveBinding":"s/2"}),
            json!({"ok":true,"id":"s","archiveBinding":"s/2"}),
            json!({"ok":false,"reason":"stale-archive"}),
        ] {
            let (socket, r) = receive(&listener, "/agent")?;
            assert_eq!(
                r,
                json!({"agent":"LocalProbe","instance":r["instance"],
                "op":"unarchive","id":"s","binding":"s/1"})
            );
            respond(socket, body.to_string())?;
        }
        Ok(())
    });
    viewer.set_archived(&undo)?;
    for _ in 0..5 {
        assert!(viewer.set_archived(&undo).is_err());
    }
    mock.join().unwrap()
}

#[cfg(windows)]
#[test]
fn desktop_pin_and_archive_never_redirect_the_chat_poller() -> Result<()> {
    use agent::{Action, Control, Event};
    use std::sync::{Arc, mpsc};
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let wire = wire::local(listener.local_addr()?);
    let instance = wire.instance.clone();
    let mock = std::thread::spawn(move || -> Result<()> {
        for step in 0..5 {
            let (socket, r) = receive(&listener, "/agent")?;
            assert_eq!(r["instance"], instance);
            if step == 1 {
                assert_eq!(
                    r,
                    json!({"agent":"LocalProbe","instance":instance,"op":"pin","id":"b","binding":"b/p0"})
                );
                respond(
                    socket,
                    json!({"ok":true,"id":"b","pinOrder":1,"pinBinding":"b/p1"}).to_string(),
                )?;
                continue;
            }
            if step == 3 {
                assert_eq!(
                    r,
                    json!({"agent":"LocalProbe","instance":instance,"op":"archive","id":"b","binding":"b/1"})
                );
                respond(
                    socket,
                    json!({"ok":true,"id":"b","archivedAt":42,"archiveBinding":"b/2"}).to_string(),
                )?;
                continue;
            }
            assert_eq!(r["op"], "browse");
            if step > 0 {
                assert_eq!(r["id"], "a");
                assert_eq!(r["revision"], "");
            }
            let mut remote = json!({"agent":"Other","local":false,"ready":true,"sessions":[],
                "archivedSessions":[]});
            if step < 4 {
                remote["sessions"] = json!([{
                    "id":"b","name":"项目","main":false,"pending":step==0,
                    "archiveBinding":"b/1","pinOrder":step/2,"pinBinding":if step==0 {"b/p0"} else {"b/p1"}
                }]);
            } else {
                remote["archivedSessions"] = json!([{
                    "id":"b","name":"项目","main":false,"pending":false,
                    "archiveBinding":"b/2","archivedAt":42
                }]);
            }
            respond(
                socket,
                json!({"ok":true,"groups":[{"agent":"LocalProbe","local":true,"ready":true,
                "sessions":[{"id":"a","name":"当前","main":true,"pending":false}]},remote],
                "view":{"id":"a","revision":"1","binding":"A/a","pending":false,
                    "stored":true,"turns":[]}})
                .to_string(),
            )?;
        }
        Ok(())
    });
    let (ctl, rx) = Control::new(
        config::Config {
            mcp: Default::default(),
            name: "LocalProbe".into(),
            workspace: std::env::current_dir()?,
        },
        true,
    );
    let (tx, events) = mpsc::channel();
    let panel = ctl.start_panel_fixture(wire, rx, Arc::new(move |event| tx.send(event).unwrap()));
    let next = || events.recv_timeout(std::time::Duration::from_secs(5));
    let Event::Chat(page, None, false) = next()? else {
        panic!("initial page")
    };
    ctl.request(Action::Pin(
        wire::locate(&page.groups, "b")
            .unwrap()
            .1
            .pin_request()
            .unwrap(),
    ));
    let Event::Chat(page, None, true) = next()? else {
        panic!("page after pin")
    };
    assert_eq!(page.view.unwrap().id, "a");
    assert_eq!(wire::locate(&page.groups, "b").unwrap().1.pin_order, 1);
    ctl.request(Action::Archive(
        wire::locate(&page.groups, "b")
            .unwrap()
            .1
            .archive_request()
            .unwrap(),
    ));
    let Event::Chat(page, None, true) = next()? else {
        panic!("refreshed page")
    };
    assert_eq!(page.view.unwrap().id, "a");
    assert_eq!(
        wire::locate(&page.groups, "b").unwrap().1.archived_at,
        Some(42)
    );
    ctl.stop_fixture();
    ctl.request(Action::Refresh);
    panel.join().unwrap();
    mock.join().unwrap()
}

#[cfg(windows)]
#[test]
fn desktop_calls_route_over_the_local_registration() -> Result<()> {
    use agent::{Action, Control, Event};
    use std::sync::{Arc, mpsc};
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let wire = wire::local(listener.local_addr()?);
    let instance = wire.instance.clone();
    let mock = std::thread::spawn(move || -> Result<()> {
        for step in 0..6 {
            let (stream, r) = receive(&listener, "/agent")?;
            assert_eq!(r["op"], "browse");
            assert_eq!(r["includeLocalThread"], true);
            assert_eq!(r["agent"], "LocalProbe");
            assert_eq!(r["instance"], instance);
            assert!(r.get("create").is_none() && r.get("key").is_none());
            if step == 0 {
                assert!(r.get("id").is_none());
            } else {
                assert_eq!(r["id"], "b");
            }
            if step == 2 {
                assert_eq!(
                    r["message"],
                    json!({"text":"给远端","request":"request-for-remote","binding":"B1/b"})
                );
            } else {
                assert!(r.get("message").is_none());
            }
            let mut groups = vec![json!({"agent":"LocalProbe","local":true,"ready":true,
            "sessions":[{"id":"a","name":"主会话","main":true,"pending":true}]})];
            if step != 3 {
                groups.push(json!({"agent":"Remote","local":false,"ready":true,
                   "sessions":[{"id":"b","name":"主会话","main":true,"pending":step==2}]}));
            }
            let (id, binding) = match step {
                0 | 5 => ("a", "A1/a"), // last response deliberately points to the wrong node
                4 => ("b", "B2/b"),
                _ => ("b", "B1/b"),
            };
            if step == 3 {
                assert_eq!(r["revision"], "rev2");
            }
            if step == 4 {
                assert_eq!(r["revision"], "");
            }
            let view = if step == 3 {
                Value::Null
            } else {
                json!({"id":id,"binding":binding,"revision":format!("rev{step}"),"pending":step==2||step==0,"stored":true,"turns":[]})
            };
            respond(
                stream,
                json!({"ok":true,"groups":groups,"view":view}).to_string(),
            )?;
        }
        Ok(())
    });
    let (ctl, rx) = Control::new(
        config::Config {
            mcp: Default::default(),
            name: "LocalProbe".into(),
            workspace: std::env::current_dir()?,
        },
        true,
    );
    let (tx, events) = mpsc::channel();
    let panel = ctl.start_panel_fixture(wire, rx, Arc::new(move |event| tx.send(event).unwrap()));
    let next = || events.recv_timeout(std::time::Duration::from_secs(5));
    assert!(matches!(next()?,Event::Chat(page,None,false) if page.view.as_ref().unwrap().id=="a"));
    ctl.request(Action::Open("b".into()));
    assert!(matches!(next()?,Event::Chat(page,None,true) if page.view.as_ref().unwrap().id=="b"));
    ctl.request(Action::Send(
        "b".into(),
        wire::Message {
            #[cfg(windows)]
            parts: vec![],
            text: "给远端".into(),
            request: "request-for-remote".into(),
            binding: "B1/b".into(),
        },
    ));
    assert!(
        matches!(next()?,Event::Chat(page,Some(_),true) if page.view.as_ref().unwrap().pending)
    );
    ctl.request(Action::Refresh);
    assert!(matches!(next()?,Event::Chat(page,None,false) if page.view.is_none()));
    ctl.request(Action::Refresh);
    assert!(
        matches!(next()?,Event::Chat(page,None,false) if page.view.as_ref().unwrap().binding=="B2/b")
    );
    ctl.request(Action::Refresh);
    assert!(matches!(next()?,Event::SyncError(msg,false) if msg=="会话标识不匹配"));
    ctl.stop_fixture();
    ctl.request(Action::Refresh);
    panel.join().unwrap();
    mock.join().unwrap()
}

#[cfg(windows)]
#[test]
fn context_usage_calls_refresh_without_chat_revision_or_local_thread() -> Result<()> {
    use agent::{Action, Control, Event};
    use std::sync::{Arc, mpsc};
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let wire = wire::local(listener.local_addr()?);
    let mock = std::thread::spawn(move || -> Result<()> {
        for i in 0..4 {
            let (stream, r) = receive(&listener, "/agent")?;
            assert_eq!(r["op"], "browse");
            assert!(r.get("contextUsage").is_none() && r.get("usageThread").is_none());
            assert_eq!(r["revision"], if i >= 2 { "same" } else { "" });
            if i > 0 {
                assert_eq!(r["id"], "b");
            }
            let id = if i == 0 { "a" } else { "b" };
            let mut view = json!({"id":id,"revision":"same","binding":id,"pending":false,"stored":true,"turns":[]});
            if i == 1 || i == 2 {
                view["contextUsage"] = json!({"used":i*30,"window":1000});
            }
            if i >= 2 {
                view.as_object_mut().unwrap().remove("turns");
            }
            respond(stream,json!({"ok":true,"groups":[
                {"agent":"LocalProbe","local":true,"ready":true,"sessions":[{"id":"a","name":"A","main":true,"pending":false}]},
                {"agent":"Remote","local":false,"ready":true,"sessions":[{"id":"b","name":"B","main":true,"pending":false}]}
                ],"view":view}).to_string())?;
        }
        Ok(())
    });
    let (ctl, rx) = Control::new(
        config::Config {
            mcp: Default::default(),
            name: "LocalProbe".into(),
            workspace: std::env::current_dir()?,
        },
        true,
    );
    let (tx, events) = mpsc::channel();
    let panel = ctl.start_panel_fixture(wire, rx, Arc::new(move |event| tx.send(event).unwrap()));
    for (action, expected) in [
        (None, None), // connection() enqueues the initial read
        (Some(Action::Open("b".into())), Some(30)),
        (Some(Action::Refresh), Some(60)),
        (Some(Action::Refresh), None),
    ] {
        if let Some(action) = action {
            ctl.request(action);
        }
        let Event::Chat(page, None, _) = events.recv_timeout(std::time::Duration::from_secs(4))?
        else {
            panic!("missing page")
        };
        let view = page.view.unwrap();
        assert_eq!(view.usage.map(|u| u.used), expected);
        assert!(view.local_thread_id.is_none());
    }
    ctl.stop_fixture();
    ctl.request(Action::Refresh);
    panel.join().unwrap();
    mock.join().unwrap()
}

#[test]
fn desktop_outline_checks_host_revision_and_grouped_creation_receipts() -> Result<()> {
    use wire::{Change, Edge, FolderTarget, LayoutRequest};
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let client = wire::local(listener.local_addr()?);
    let group: wire::Group = serde_json::from_value(json!({
        "agent":"LocalProbe", "local":true, "ready":true,
        "sessions":[{"id":"host","main":true,"pending":false,"name":"开发"}],
        "outline":{"binding":"v1","members":{},"folders":[
            {"id":"p","parent":"","name":"项目"},{"id":"q","parent":"p","name":"资料"}]}
    }))?;
    let request = LayoutRequest {
        owner: "host".into(),
        binding: "v1".into(),
        change: Change::OrderRow {
            item: "host".into(),
            parent: "p".into(),
            anchor: "q".into(),
            edge: Edge::After,
        },
    };
    let mut target = group.create_target().unwrap();
    target.folder = Some(FolderTarget {
        id: "q".into(),
        binding: "v1".into(),
    });
    assert!(target.matches(&group));
    request.check(std::slice::from_ref(&group))?;
    let mut stale = group.clone();
    stale.outline.as_mut().unwrap().binding = "v2".into();
    assert!(!target.matches(&stale) && request.check(&[stale]).is_err());
    let mock = std::thread::spawn(move || -> Result<()> {
        for step in 0..3 {
            let (stream, r) = receive(&listener, "/agent")?;
            assert_eq!(r["agent"], "LocalProbe");
            assert_eq!(r["op"], "order-row");
            assert_eq!(r["binding"], "v1");
            assert_eq!(r["owner"], "host");
            assert_eq!(r["item"], "host");
            assert_eq!(r["parent"], "p");
            assert_eq!(r["anchor"], "q");
            assert_eq!(r["edge"], "after");
            assert_eq!(r.as_object().unwrap().len(), 9);
            respond(
                stream,
                json!({"ok":true,"owner":if step==1{"wrong"}else{"host"},
                "item":"host","outline":{"binding":if step==2{"v1"}else{"v2"}}})
                .to_string(),
            )?;
        }
        for step in 0..3 {
            let (stream, r) = receive(&listener, "/agent")?;
            assert_eq!(r["op"], "create-session");
            assert_eq!(r["folder"], "q");
            assert_eq!(r["outlineBinding"], "v1");
            assert!(r.get("binding").is_none());
            assert!(r.get("message").is_none());
            let answer = json!({"ok":true,"groups":[{"agent":"LocalProbe","local":true,"ready":true,
                "outline":{"binding":if step==2{"v1"}else{"v2"},"members":{"two":if step==1{"other"}else{"q"}},
                    "folders":[{"id":"q","name":"资料","parent":""}]},
                "sessions":[{"id":"host","main":true,"pending":false,"name":"开发"},
                    {"id":"two","key":"two","main":false,"name":"设计","icon":"chat","appearanceVersion":1,"pending":false}]}],
                "view":{"id":"two","binding":"B/two","pending":false,"stored":true,"revision":"B/two/1","turns":[]}});
            respond(stream, answer.to_string())?;
        }
        Ok(())
    });
    for step in 0..3 {
        assert_eq!(client.organize(&request).is_ok(), step == 0);
    }
    for step in 0..3 {
        let result = client.page(
            wire::Target::NewSession {
                target: &target,
                name: "设计",
                icon: "chat",
            },
            "",
            None,
            None,
            #[cfg(windows)]
            |_| {},
        );
        assert_eq!(result.is_ok(), step == 0);
    }
    mock.join().unwrap()
}

#[test]
fn create_session_calls_require_local_owner_and_exact_appearance() -> Result<()> {
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let w = wire::local(listener.local_addr()?);
    let mock = std::thread::spawn(move || -> Result<()> {
        for step in 0..9 {
            let (stream, r) = receive(&listener, "/agent")?;
            assert_eq!(r["op"], "create-session");
            assert_eq!(r["owner"], "local-main");
            assert_eq!(r["agent"], "LocalProbe");
            assert_eq!(r["name"], "会话 02");
            assert_eq!(r["icon"], "compass");
            assert!(r["instance"].is_string());
            assert_eq!(r.as_object().unwrap().len(), 6);
            let mut response = json!({"ok":true,"groups":[{"agent":"LocalProbe","local":true,"ready":true,"sessions":[
                {"id":"local-main","key":"main","main":true,"name":"会话 01","pending":false},
                {"id":"two","key":"local-two","main":false,"name":"会话 02","icon":"compass","appearanceVersion":1,"pending":false}]}],
                "view":{"id":"two","binding":"B/two","pending":false,"stored":true,"revision":"B/two/1","turns":[]}});
            match step {
                1 => response["groups"][0]["local"] = json!(false),
                2 => response["groups"][0]["sessions"][0]["id"] = json!("other"),
                3 => response["groups"][0]["sessions"][1]["icon"] = json!("chat"),
                4 => response["groups"][0]["sessions"][1]["name"] = json!("changed"),
                5 => response["view"]["id"] = json!("local-main"),
                6 => response["view"]["turns"] = json!(null),
                7 => response["groups"][0]["sessions"][1]["key"] = json!("main"),
                8 => response = json!({"ok":false,"reason":"session-exists"}),
                _ => {}
            }
            respond(stream, response.to_string())?;
        }
        Ok(())
    });
    for step in 0..9 {
        let page = w.page(
            wire::Target::NewSession {
                target: &wire::CreateTarget {
                    owner: "local-main".into(),
                    remote_binding: None,
                    folder: None,
                },
                name: "会话 02",
                icon: "compass",
            },
            "",
            None,
            None,
            #[cfg(windows)]
            |_| {},
        );
        assert_eq!(page.is_ok(), step == 0, "case {step}");
        if step == 8 {
            assert!(page.unwrap_err().to_string().contains("同名会话"))
        }
    }
    mock.join().unwrap()
}

#[test]
fn remote_creation_uses_the_selected_registration_and_rejects_misdirected_replies() -> Result<()> {
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let w = wire::local(listener.local_addr()?);
    let target = wire::CreateTarget {
        owner: "remote-main".into(),
        remote_binding: Some("selected-registration".into()),
        folder: None,
    };
    let mock = std::thread::spawn(move || -> Result<()> {
        for step in 0..8 {
            let (stream, r) = receive(&listener, "/agent")?;
            assert_eq!(r["agent"], "LocalProbe");
            assert!(r["instance"].is_string());
            assert_eq!(r["op"], "create-session");
            assert_eq!(r["owner"], "remote-main");
            assert_eq!(r["binding"], "selected-registration");
            assert_eq!(r["name"], "会话 02");
            assert_eq!(r["icon"], "compass");
            assert_eq!(r.as_object().unwrap().len(), 7);
            let mut page = json!({"ok":true, "groups":[
                {"agent":"LocalProbe","local":true,"ready":true,"sessions":[
                    {"id":"local-main","name":"会话 01","main":true,"pending":false}]},
                {"agent":"LocalProbe","local":false,"ready":true,"createBinding":"selected-registration","sessions":[
                    {"id":"remote-main","name":"会话 01","main":true,"pending":false},
                    {"id":"new","key":"key-2","name":"会话 02","main":false,"pending":false,"appearanceVersion":1,"icon":"compass"}]}],
                "view":{"id":"new","binding":"selected-registration/new","revision":"rev","stored":true,"pending":false,"turns":[]}});
            match step {
                1 => page["groups"][1]["local"] = json!(true),
                2 => page["groups"][1]["ready"] = json!(false),
                3 => page["groups"][1]["createBinding"] = json!("replacement"),
                4 => page["groups"][1]["createBinding"] = json!(null),
                5 => page["groups"][1]["sessions"][0]["id"] = json!("another"),
                6 => page["view"]["localThreadId"] = json!("wrong"),
                7 => page["view"]["id"] = json!("local-main"),
                _ => (),
            }
            respond(stream, page.to_string())?;
        }
        Ok(())
    });
    for step in 0..8 {
        let page = w.page(
            wire::Target::NewSession {
                target: &target,
                name: "会话 02",
                icon: "compass",
            },
            "",
            None,
            None,
            #[cfg(windows)]
            |_| {},
        );
        assert_eq!(page.is_ok(), step == 0, "case {step}");
    }
    mock.join().unwrap()
}

#[test]
fn new_context_calls_require_a_fresh_complete_receipt_for_the_original_target() -> Result<()> {
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let w = wire::local(listener.local_addr()?);
    let mock = std::thread::spawn(move || -> Result<()> {
        for step in 0..7 {
            let (stream, r) = receive(&listener, "/agent")?;
            assert_eq!(r["op"], "new-context");
            assert_eq!(r["agent"], "LocalProbe");
            assert_eq!(r["id"], "b");
            assert_eq!(r["binding"], "B1/b");
            assert_eq!(r["revision"], "B1/b/3");
            assert!(r["instance"].is_string());
            assert_eq!(r.as_object().unwrap().len(), 6);
            let id = if step == 1 { "a" } else { "b" };
            let mut response = json!({"ok":true,"groups":[{"agent":"B","local":false,"ready":true,"sessions":[{"name":"main","id":id,"main":true,"pending":false}]}],
                "view":{"id":id,"binding":"B1/b/c1","pending":false,"stored":true,"canStartContext":false,"revision":"B1/b/c1/4",
                    "turns":[{"question":"q","answer":"a","state":"completed","contextAfter":true}]}});
            match step {
                2 => response["view"]["binding"] = json!("B1/b"),
                3 => response["view"]["revision"] = json!("B1/b/3"),
                4 => response["view"]["turns"][0]["contextAfter"] = json!(false),
                5 => response["view"]["stored"] = json!(false),
                6 => response = json!({"ok":false,"reason":"busy"}),
                _ => (),
            }
            respond(stream, response.to_string())?;
        }
        Ok(())
    });
    for step in 0..7 {
        assert_eq!(w.new_context("b", "B1/b", "B1/b/3").is_ok(), step == 0);
    }
    mock.join().unwrap()
}

#[test]
fn configure_calls_keep_target_and_reject_stale_receipts() -> Result<()> {
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let w = wire::local(listener.local_addr()?);
    let mock = std::thread::spawn(move || -> Result<()> {
        for step in 0..4 {
            let (stream, r) = receive(&listener, "/agent")?;
            assert_eq!(r["op"], "configure");
            assert_eq!(r["agent"], "LocalProbe");
            assert_eq!(r["id"], "b");
            assert_eq!(r["binding"], "B1/b");
            assert_eq!(r["serial"], 4);
            assert_eq!(r["settings"], json!(test_settings(true)));
            assert!(r.get("message").is_none());
            let id = if step == 1 { "a" } else { "b" };
            respond(stream,json!({"ok":true,"groups":[{"agent":"B","local":false,"ready":true,"sessions":[{"name":"main","id":id,"main":true,"pending":false}]}],
                "view":{"id":id,"binding":if step==2{"B2/b"}else{"B1/b"},"pending":false,"stored":true,"turns":[],"revision":"r","execution":{
                  "serial":if step==3{4}else{5},"current":test_settings(true),"options":models()
                }}}).to_string())?;
        }
        Ok(())
    });
    for step in 0..4 {
        assert_eq!(
            w.configure("b", "B1/b", 4, &test_settings(true)).is_ok(),
            step == 0
        );
    }
    mock.join().unwrap()
}

fn test_settings(fast: bool) -> execution::Settings {
    if fast {
        execution::Settings {
            executor: execution::Executor::Codex,
            model: "gpt-6.2-sol".into(),
            effort: "xhigh".into(),
            fast: true,
        }
    } else {
        execution::Settings::default()
    }
}
fn models() -> Vec<execution::Model> {
    [false, true]
        .into_iter()
        .map(test_settings)
        .map(|s| execution::Model {
            executor: s.executor,
            id: s.model,
            efforts: vec![s.effort],
            fast: s.fast,
        })
        .collect()
}

#[test]
fn new_and_resumed_calls() -> Result<()> {
    let leaked =
        json!({"id":"test","protocol":"object-v1","agent":"LocalProbe","question":"not allowed"});
    assert!(serde_json::from_value::<wire::Call>(leaked).is_err());
    let (exe, cfg) = fixture(&[])?;
    let dir = cfg.workspace.clone();
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let w = wire::local(listener.local_addr()?);
    let mock = std::thread::spawn(move || -> Result<()> {
        for (error, text) in [(true, "2"), (false, "3"), (false, "2")] {
            let (stream, r) = receive(&listener, "/mcp")?;
            assert_eq!(r["method"], "tools/call");
            assert_eq!(
                r["params"],
                json!({"name":"rewire_eval","arguments":{"code":"1 + 1"}})
            );
            let body = json!({"jsonrpc":"2.0","id":r["id"],"result":{"isError":error,"content":[{"type":"text","text":text}]}});
            respond(stream, body.to_string())?;
        }
        let mut instance = String::new();
        let mut id = String::from("11111111-1111-4111-8111-111111111111");
        for (index, op) in [
            "hello", "browse", "take", "beat", "started", "done", "take", "beat", "started",
            "done", "leave",
        ]
        .iter()
        .enumerate()
        {
            if index == 6 {
                id = String::from("22222222-2222-4222-8222-222222222222");
            }
            let (stream, r) = receive(&listener, "/agent")?;
            assert_eq!(r["agent"], "LocalProbe");
            assert_eq!(r["op"], *op);
            assert!(!r.to_string().contains("PRIVATE_ACTIVITY"));
            assert!(r.get("sessionId").is_none());
            if index == 0 {
                instance = r["instance"].as_str().unwrap().into();
            }
            assert_eq!(r["instance"], instance);
            if matches!(*op, "started" | "done" | "beat") {
                assert_eq!(r["lease"], "lease");
                assert_eq!(r["id"], id)
            }
            let body=match *op{
                "hello"=>{assert_eq!(r["protocol"],"object-v1");assert_eq!(r["executionVersion"],1);json!({"ok":true,"protocol":"object-v1","executionVersion":1})}
                "browse"=>{
                    assert_eq!(r["create"], "测试");
                    assert!(r.get("id").is_none() && r.get("message").is_none());
                    json!({"ok":true,"groups":[{"agent":"LocalProbe","local":true,"ready":true,
                        "sessions":[{"id":"s1","name":"主会话","main":true,"pending":false},{"id":"s2","name":"测试","main":false,"pending":false}]}],
                        "view":{"id":"s2","binding":"local/s2","pending":false,"stored":true,"revision":"r1","turns":[]}})
                }
                "take"=>json!({"ok":true,"call":{"id":id,"protocol":"object-v1","agent":"LocalProbe","thread":if index==2{None}else{Some("thread-A")}},"lease":"lease","sessionId":"s2","execution":test_settings(index==6)}),
                "started"=>{assert_eq!(r["thread"],"thread-A");assert_eq!(r["turn"],if index==4{"turn-A"}else{"turn-A2"});json!({"ok":true})}
                "done"=>{assert!(r.get("text").is_none());json!({"ok":true})}
                _=>json!({"ok":true}),
            }.to_string();
            respond(stream, body)?;
        }
        Ok(())
    });
    assert!(w.check_evaluator().is_err());
    assert!(w.check_evaluator().is_err());
    w.check_evaluator()?;
    w.register(&"0".repeat(64), Some(&models()))?;
    let page = w.page(
        wire::Target::CreateLocal("测试"),
        "",
        None,
        None,
        #[cfg(windows)]
        |_| {},
    )?;
    assert_eq!(page.groups[0].sessions.len(), 2);
    let mut harness = codex::Harness::default();
    let (client, metas) = harness.connect(&exe, &dir, &AtomicBool::new(false))?;
    assert_eq!(metas, models());
    for _ in 0..2 {
        let lease = w.take()?.unwrap();
        let (tx, rx) = std::sync::mpsc::channel();
        let (answer, usage) = codex::execute(
            &cfg,
            &w,
            &lease,
            &client,
            &AtomicBool::new(false),
            std::sync::Arc::new(move |event| {
                if let worker::Event::Progress(t) = event {
                    tx.send(t).unwrap()
                }
            }),
        )?;
        // Both fresh and warm calls initially have no visible activity.
        // The process trace below still contains just one App Server.
        let mut frames = rx.into_iter();
        let initial = frames.next().unwrap();
        assert_eq!(initial.status, activity::Status::Running);
        assert!(initial.steps.is_empty());
        let t = frames.last().unwrap();
        assert_eq!(t.session, "s2");
        assert_eq!(t.call, lease.call.id);
        assert_eq!(t.status, activity::Status::Done);
        assert_eq!(t.total, 2);
        assert!(t.steps[0].title.contains("PRIVATE_ACTIVITY.md"));
        assert_eq!(t.steps[1].title, "正在执行");
        assert_eq!(
            answer,
            if lease.call.thread.is_none() {
                "测试通过"
            } else {
                ""
            }
        );
        w.finish(&lease, usage)?;
    }
    w.leave();
    mock.join().unwrap()?;
    drop(harness);
    assert_trace(&dir, 1, 1, 0, 2, 0)?;
    clean_fixture(&dir, &[])
}

#[test]
fn parallel_session_calls() -> Result<()> {
    use std::{
        sync::{Arc, Mutex},
        time::Duration,
    };
    let (exe, cfg) = fixture(&["parallel"])?;
    let dir = cfg.workspace.clone();
    let control = Arc::new(worker::Worker::new(cfg.clone()));
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let w = wire::local(listener.local_addr()?);
    let states = Arc::new(Mutex::new(Vec::<(worker::State, String)>::new()));
    let reported = states.clone();
    let poller = control.clone();
    let gate = dir.join("release-A");
    let mock = std::thread::spawn(move || -> Result<()> {
        let a = "11111111-1111-4111-8111-111111111111";
        let b = "22222222-2222-4222-8222-222222222222";
        let mut granted = 0;
        let mut started = vec![];
        let mut done = vec![];
        let start = std::time::Instant::now();
        loop {
            ensure!(start.elapsed().as_secs() < 16, "poll loop timed out");
            let (stream, r) = receive(&listener, "/agent")?;
            assert_eq!(r["agent"], "LocalProbe");
            let mut body = json!({"ok":true});
            match r["op"].as_str().unwrap() {
                "hello" => {
                    assert_eq!(r["ready"], true);
                    body["protocol"] = json!("object-v1");
                    body["executionVersion"] = json!(1);
                    assert_eq!(r["models"], json!(models()));
                }
                "take" if granted == 0 || (granted == 1 && started == [a]) => {
                    let (key, id) = if granted == 0 { ("A", a) } else { ("B", b) };
                    granted += 1;
                    body = json!({"ok":true,"call":{"id":id,"protocol":"object-v1","agent":"LocalProbe","thread":format!("thread-{key}")},"lease":key,"sessionId":format!("local-{key}"),"execution":test_settings(key=="B")});
                }
                "take" => {
                    // The last receipt and the next take use separate connections.
                    // Wait for the worker's idle event before ending the poll loop.
                    if done == [b, a]
                        && reported
                            .lock()
                            .unwrap()
                            .last()
                            .is_some_and(|(s, _)| *s == worker::State::Ready)
                    {
                        poller.request_stop();
                        respond(stream, body.to_string())?;
                        break;
                    }
                    std::thread::sleep(Duration::from_millis(10));
                }
                op @ ("started" | "beat" | "done") => {
                    let (key, id) = if r["id"] == a { ("A", a) } else { ("B", b) };
                    assert_eq!(r["id"], id);
                    assert_eq!(r["lease"], key);
                    if op == "started" {
                        assert_eq!(r["thread"], format!("thread-{key}"));
                        assert_eq!(r["turn"], format!("turn-{key}"));
                        started.push(id);
                    } else if op == "done" {
                        assert_eq!(started, [a, b]);
                        assert_eq!(id, if done.is_empty() { b } else { a });
                        done.push(id);
                        if id == b {
                            std::fs::write(&gate, "")?;
                        }
                    }
                }
                _ => anyhow::bail!("unexpected report: {r}"),
            }
            respond(stream, body.to_string())?;
        }
        Ok(())
    });
    let seen = states.clone();
    let (progress_tx, progress_rx) = std::sync::mpsc::channel();
    let notify: Arc<dyn Fn(worker::Event) + Send + Sync> = Arc::new(move |e| {
        if let worker::Event::Status(state, label) = e {
            seen.lock().unwrap().push((state, label));
        } else if let worker::Event::Progress(t) = e {
            progress_tx.send(t).unwrap();
        }
    });
    let mut harness = codex::Harness::default();
    let result = control.poll(&cfg, &"0".repeat(64), &w, &notify, &mut 1, || {
        harness.connect(&exe, &dir, &AtomicBool::new(false))
    });
    mock.join().unwrap()?;
    result?;
    let complete: Vec<_> = progress_rx
        .try_iter()
        .filter(|t| t.status == activity::Status::Done)
        .collect();
    assert_eq!(complete.len(), 2);
    for (t, key) in complete.iter().zip(["B", "A"]) {
        assert_eq!(t.session, format!("local-{key}"));
        assert_eq!(t.steps.len(), 1);
        assert_eq!(t.steps[0].title, format!("调用工具 tool_{key}"));
        assert_eq!(
            t.call,
            if key == "B" {
                "22222222-2222-4222-8222-222222222222"
            } else {
                "11111111-1111-4111-8111-111111111111"
            }
        );
    }
    let states = states.lock().unwrap();
    assert!(
        states
            .iter()
            .any(|(s, t)| *s == worker::State::Busy && t.starts_with("2 "))
    );
    assert_eq!(
        states.iter().map(|(s, _)| *s).collect::<Vec<_>>(),
        [
            worker::State::Ready,
            worker::State::Busy,
            worker::State::Busy,
            worker::State::Busy,
            worker::State::Ready
        ]
    );
    assert!(states[1].1.starts_with("1 ") && states[3].1.starts_with("1 "));
    drop(harness);
    assert_trace(&dir, 1, 0, 2, 2, 0)?;
    clean_fixture(&dir, &["parallel"])
}

#[test]
fn heartbeat_timeout_keeps_one_turn_and_restores_polling() -> Result<()> {
    use std::{
        sync::{Arc, Mutex},
        time::{Duration, Instant},
    };
    let modes = ["activity", "heartbeat"];
    let (exe, cfg) = fixture(&modes)?;
    let gate = cfg.workspace.join("release-A");
    let listener = TcpListener::bind("127.0.0.1:0")?;
    listener.set_nonblocking(true)?;
    let wire = wire::local(listener.local_addr()?);
    let control = Arc::new(worker::Worker::new(cfg.clone()));
    let poller = control.clone();
    let states = Arc::new(Mutex::new(Vec::new()));
    let seen = states.clone();
    let notify: worker::Notify = Arc::new(move |e| {
        if let worker::Event::Status(state, _) = e {
            seen.lock().unwrap().push(state);
        }
    });
    let mock = std::thread::spawn(move || -> Result<()> {
        let task = lease("A");
        let (mut granted, mut started, mut recovered, mut done) = (false, false, false, false);
        let mut pending = None;
        let mut missed: Option<Instant> = None;
        let start = Instant::now();
        loop {
            ensure!(
                start.elapsed() < Duration::from_secs(21),
                "polling did not recover"
            );
            let (stream, r) = match receive(&listener, "/agent") {
                Err(e)
                    if e.downcast_ref::<std::io::Error>()
                        .is_some_and(|e| e.kind() == std::io::ErrorKind::WouldBlock) =>
                {
                    std::thread::sleep(Duration::from_millis(5));
                    continue;
                }
                other => other?,
            };
            let mut body = json!({"ok":true});
            match r["op"].as_str().unwrap() {
                "hello" if !granted => {
                    body = json!({"ok":true,"protocol":"object-v1","executionVersion":1})
                }
                "take" if !granted => {
                    granted = true;
                    body = json!({"ok":true,"call":{"id":task.call.id,"protocol":"object-v1","agent":"LocalProbe","thread":"thread-A"},"lease":task.lease,"sessionId":"local-A","execution":test_settings(false)});
                }
                "take" if !recovered => {
                    ensure!(
                        pending.is_none() && missed.is_none(),
                        "new take before confirmation"
                    );
                    pending = Some(stream);
                    continue;
                }
                "take" if done => {
                    poller.request_stop();
                    respond(stream, body.to_string())?;
                    return Ok(());
                }
                "take" => {
                    // Only a new take can let the original Codex turn finish.
                    if !gate.exists() {
                        std::fs::write(&gate, "")?;
                    }
                }
                op @ ("beat" | "started" | "done") => {
                    assert_eq!(r["id"], task.call.id);
                    assert_eq!(r["lease"], task.lease);
                    match op {
                        "started" => {
                            assert!(!started);
                            started = true;
                        }
                        "beat" if started && !recovered => {
                            if let Some(t) = missed {
                                ensure!(
                                    t.elapsed() >= Duration::from_millis(8900),
                                    "missing backoff"
                                );
                                recovered = true;
                            } else {
                                // Simulate a stalled relay on both open connections.
                                assert!(pending.is_some());
                                missed = Some(Instant::now());
                                std::thread::sleep(Duration::from_millis(8250));
                                drop(pending.take());
                                continue;
                            }
                        }
                        "done" => {
                            assert!(recovered && gate.exists() && !done);
                            done = true;
                        }
                        _ => (),
                    }
                }
                _ => anyhow::bail!("unexpected report: {r}"),
            }
            respond(stream, body.to_string())?;
        }
    });
    let mut harness = codex::Harness::default();
    let result = control.poll(&cfg, &"0".repeat(64), &wire, &notify, &mut 1, || {
        harness.connect(&exe, &cfg.workspace, &AtomicBool::new(false))
    });
    mock.join().unwrap()?;
    result?;
    use worker::State::{Busy, Reconnecting};
    assert!(
        states
            .lock()
            .unwrap()
            .windows(3)
            .any(|s| s == [Busy, Reconnecting, Busy])
    );
    drop(harness);
    assert_trace(&cfg.workspace, 1, 0, 1, 1, 0)?;
    clean_fixture(&cfg.workspace, &modes)
}

fn assert_trace(
    dir: &std::path::Path,
    pids: usize,
    starts: usize,
    resumes: usize,
    turns: usize,
    interrupts: usize,
) -> Result<()> {
    let trace = std::fs::read_to_string(dir.join("trace"))?;
    for (label, want) in [
        ("pid ", pids),
        ("thread/start", starts),
        ("thread/resume", resumes),
        ("turn/start", turns),
        ("turn/interrupt", interrupts),
    ] {
        assert_eq!(
            trace.lines().filter(|s| s.starts_with(label)).count(),
            want,
            "{label}: {trace}"
        );
    }
    Ok(())
}

fn fixture(modes: &[&str]) -> Result<(std::path::PathBuf, config::Config)> {
    let dir = std::env::temp_dir().join(format!("Rewire-fixture-{}", uuid::Uuid::new_v4()));
    std::fs::create_dir(&dir)?;
    for mode in modes {
        std::fs::write(dir.join(mode), "")?;
    }
    let exe = dir.join("fixture.exe");
    if let Some(mock) = std::env::var_os("REWIRE_TEST_STDIO") {
        std::fs::copy(mock, &exe)?;
    } else {
        let status = Command::new("rustc")
            .args([
                "--edition=2024",
                "-C",
                "debuginfo=0",
                "../../tests/support/stdio.rs",
                "-o",
            ])
            .arg(&exe)
            .status()?;
        ensure!(status.success(), "fixture build failed");
    }
    Ok((
        exe,
        config::Config {
            mcp: Default::default(),
            name: "LocalProbe".into(),
            workspace: dir,
        },
    ))
}

fn clean_fixture(dir: &std::path::Path, modes: &[&str]) -> Result<()> {
    for file in [
        "fixture.exe",
        "fixture.pdb",
        "trace",
        "sent",
        "allow-reply",
        "running-B",
        "holding",
        "cancelled",
        "release-A",
    ]
    .iter()
    .chain(modes)
    {
        let path = dir.join(file);
        if path.is_file() {
            std::fs::remove_file(path)?;
        }
    }
    std::fs::remove_dir(dir)?;
    Ok(())
}

fn lease(key: &str) -> wire::Lease {
    let id = if key == "A" {
        "11111111-1111-4111-8111-111111111111"
    } else {
        "22222222-2222-4222-8222-222222222222"
    };
    wire::Lease {
        journal: None,
        resume: false,
        session_id: Some(format!("s-{key}")),
        call: wire::Call {
            id: id.into(),
            thread: Some(format!("thread-{key}")),
            agent: "LocalProbe".into(),
            protocol: "object-v1".into(),
        },
        lease: format!("lease-{key}"),
        execution: test_settings(key == "B"),
    }
}

fn until(check: impl Fn() -> bool) -> Result<()> {
    use std::time::{Duration, Instant};
    let deadline = Instant::now() + Duration::from_secs(6);
    while !check() {
        ensure!(Instant::now() < deadline, "fixture timed out");
        std::thread::sleep(Duration::from_millis(10));
    }
    Ok(())
}

fn scenario(
    modes: &[&str],
    test: impl FnOnce(&std::path::Path, &config::Config, &wire::Wire) -> Result<()>,
) -> Result<()> {
    let (exe, cfg) = fixture(modes)?;
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let w = wire::local(listener.local_addr()?);
    let revoke = modes.contains(&"interrupt");
    let mock = std::thread::spawn(move || -> Result<()> {
        loop {
            let (stream, r) = receive(&listener, "/agent")?;
            let op = r["op"].as_str().unwrap();
            let reject = op == "started" && revoke && r["id"] == lease("A").call.id;
            respond(stream, json!({"ok":!reject}).to_string())?;
            if op == "leave" {
                return Ok(());
            }
            let key = if r["id"] == lease("A").call.id {
                "A"
            } else {
                "B"
            };
            assert_eq!(r["lease"], lease(key).lease);
            if op == "started" {
                assert_eq!(r["thread"], format!("thread-{key}"));
                assert_eq!(r["turn"], format!("turn-{key}"));
            } else {
                assert_eq!(op, "beat");
            }
        }
    });
    let result = test(&exe, &cfg, &w);
    w.leave();
    mock.join().unwrap()?;
    result?;
    clean_fixture(&cfg.workspace, modes)
}

fn run_call(
    cfg: &config::Config,
    w: &wire::Wire,
    c: &codex::Client,
    key: &str,
    stop: &AtomicBool,
) -> Result<String> {
    codex::execute(cfg, w, &lease(key), c, stop, std::sync::Arc::new(|_| {})).map(|v| v.0)
}

#[test]
fn cancel_uses_the_observed_target_and_requires_a_matching_snapshot() -> Result<()> {
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let viewer = wire::Wire::at("Viewer", &listener.local_addr()?.to_string());
    let mock = std::thread::spawn(move || -> Result<()> {
        let reply = json!({"ok":true,
            "groups":[{"agent":"Executor","local":false,"ready":true,
                "sessions":[{"id":"s","name":"test","main":true,"pending":true}]}],
            "view":{"id":"s","binding":"b","revision":"2","stored":true,"pending":true,
                "turns":[{"id":"a","question":"test","answer":"已取消","state":"cancelled"}],
                "control":{"online":true,"paused":false,"busy":true,"supported":true,
                    "version":"v","waitingCalls":[],"currentCall":{"id":"a",
                        "state":"finishing","source":"test","selector":"replyTo:",
                        "summary":"test","at":1,"async":false}}}});
        for case in 0..6 {
            let (socket, r) = receive(&listener, "/agent")?;
            assert_eq!(
                r,
                json!({"agent":"Viewer","instance":r["instance"],"op":"cancel-call",
                "id":"s","binding":"b","controlVersion":"v","callId":"a"})
            );
            let mut body = reply.clone();
            match case {
                0 => {}
                1 => body["view"]["binding"] = json!("other"),
                2 => body["view"]["turns"][0]["state"] = json!("completed"),
                3 => body["view"]["control"]["currentCall"]["state"] = json!("running"),
                4 => body["view"]["turns"] = Value::Null,
                _ => body = json!({"ok":false,"reason":"stale-call"}),
            }
            respond(socket, body.to_string())?;
        }
        Ok(())
    });
    assert!(viewer.cancel_call("s", "b", "v", "").is_err());
    let page = viewer.cancel_call("s", "b", "v", "a")?;
    let control = page.view.unwrap().control.unwrap();
    assert!(!control.current_call.unwrap().can_cancel);
    for _ in 1..6 {
        assert!(viewer.cancel_call("s", "b", "v", "a").is_err());
    }
    mock.join().unwrap()
}

#[test]
fn remote_activity_is_on_demand_and_a_stalled_upload_cannot_stop_a_turn() -> Result<()> {
    let (exe, cfg) = fixture(&["activity"])?;
    let dir = cfg.workspace.clone();
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let wire = wire::local(listener.local_addr()?);
    let viewer = wire::Wire::at("Viewer", &listener.local_addr()?.to_string());
    let task = lease("A");
    let page: wire::Page = serde_json::from_value(json!({
        "groups":[{"agent":"LocalProbe","local":false,"ready":true,"sessions":[
            {"id":"s-A","name":"test","main":true,"pending":true}]}],
        "view":{"id":"s-A","binding":"binding","revision":"1","stored":true,
            "pending":true,"activityStream":"stream",
            "control":{"online":true,"paused":false,"busy":true,"supported":true,
                "version":"v","waitingCalls":[],"currentCall":{"id":task.call.id,
                    "state":"running","source":"test","selector":"replyTo:","summary":"test",
                    "at":1,"async":false}}}
    }))?;
    let watch = activity::remote::Watch::for_page(&page).unwrap();
    let read = std::thread::spawn(move || -> Result<()> {
        let mut snapshot = None;
        watch.read(&viewer, &mut snapshot)?;
        let t = snapshot.as_ref().unwrap();
        assert_eq!(t.steps[0].title, "读取 PRIVATE_ACTIVITY.md");
        assert_eq!(t.steps[1].title, "更新进度");
        assert_eq!(t.call, lease("A").call.id);
        assert_eq!(t.session, "s-A");
        Ok(())
    });
    let mock = std::thread::spawn(move || -> Result<()> {
        let mut waiting = None;
        let mut uploading = None;
        let mut started = false;
        loop {
            let (socket, r) = receive(&listener, "/agent")?;
            let mut response = json!({"ok":true});
            match r["op"].as_str().unwrap() {
                "activity-watch" => {
                    assert_eq!(r["agent"], "Viewer");
                    assert_eq!(r["call"], lease("A").call.id);
                    assert_eq!(r["after"], 0);
                    waiting = Some(socket);
                    continue;
                }
                "started" => started = true,
                "beat" if started && waiting.is_some() => response["activityAfter"] = json!(0),
                "beat" => {
                    if let Some(stalled) = uploading.take() {
                        // The executor must still heartbeat while the separate
                        // activity request is awaiting an acknowledgement.
                        respond(stalled, json!({"ok":false}).to_string())?;
                        std::fs::write(dir.join("release-A"), "")?;
                    }
                }
                "activity-send" => {
                    assert_eq!(r["lease"], lease("A").lease);
                    assert!(!r.to_string().contains("正在执行"));
                    assert!(!r.to_string().contains("ignored"));
                    assert_eq!(r["frame"]["total"], 2);
                    respond(
                        waiting.take().unwrap(),
                        json!({
                            "ok":true,"stream":"stream","frame":r["frame"]
                        })
                        .to_string(),
                    )?;
                    uploading = Some(socket);
                    continue;
                }
                "leave" => {
                    respond(socket, response.to_string())?;
                    return Ok(());
                }
                other => anyhow::bail!("unexpected operation {other}"),
            }
            respond(socket, response.to_string())?;
        }
    });
    let mut harness = codex::Harness::default();
    let stop = AtomicBool::new(false);
    let (client, _) = harness.connect(&exe, &cfg.workspace, &stop)?;
    let result = run_call(&cfg, &wire, &client, "A", &stop);
    wire.leave();
    result?;
    read.join().unwrap()?;
    mock.join().unwrap()?;
    drop(harness);
    assert_trace(&cfg.workspace, 1, 0, 1, 1, 0)?;
    clean_fixture(&cfg.workspace, &["activity"])
}

#[test]
fn reversed_replies_route_to_the_correct_calls() -> Result<()> {
    scenario(&["reverse"], |exe, cfg, w| {
        let stop = AtomicBool::new(false);
        let mut harness = codex::Harness::default();
        let (client, _) = harness.connect(exe, &cfg.workspace, &stop)?;
        std::thread::scope(|s| -> Result<()> {
            let a = s.spawn(|| run_call(cfg, w, &client, "A", &stop));
            run_call(cfg, w, &client, "B", &stop)?;
            a.join().unwrap()?;
            Ok(())
        })?;
        assert_trace(&cfg.workspace, 1, 0, 2, 2, 0)
    })
}

#[test]
fn cancelled_calls_handle_a_late_start_reply() -> Result<()> {
    scenario(&["parallel", "late"], |exe, cfg, w| {
        let dir = &cfg.workspace;
        let stop = AtomicBool::new(false);
        let mut harness = codex::Harness::default();
        let (client, _) = harness.connect(exe, dir, &stop)?;
        std::thread::scope(|s| -> Result<()> {
            let a = s.spawn(|| run_call(cfg, w, &client, "A", &stop));
            until(|| dir.join("sent").is_file())?;
            stop.store(true, std::sync::atomic::Ordering::Release);
            assert!(a.join().unwrap().is_err());
            std::fs::write(dir.join("allow-reply"), "")?;
            Ok(())
        })?;
        until(|| dir.join("cancelled").is_file())?;
        run_call(cfg, w, &client, "B", &AtomicBool::new(false))?;
        assert_trace(dir, 1, 0, 2, 2, 1)
    })
}

#[test]
fn revoked_calls_only_interrupt_their_own_turn() -> Result<()> {
    scenario(&["parallel", "interrupt"], |exe, cfg, w| {
        let dir = &cfg.workspace;
        let stop = AtomicBool::new(false);
        let mut harness = codex::Harness::default();
        let (client, _) = harness.connect(exe, dir, &stop)?;
        std::thread::scope(|s| -> Result<()> {
            let b = s.spawn(|| run_call(cfg, w, &client, "B", &stop));
            until(|| dir.join("running-B").is_file())?;
            // A second lease for an active thread may not start a second turn.
            assert!(run_call(cfg, w, &client, "B", &stop).is_err());
            let err = run_call(cfg, w, &client, "A", &stop).unwrap_err();
            assert!(err.is::<wire::Revoked>());
            until(|| dir.join("cancelled").is_file())?;
            b.join().unwrap()?;
            Ok(())
        })?;
        assert_trace(dir, 1, 0, 2, 2, 1)
    })
}

#[test]
fn calls_after_crash_or_unload_resume_without_replay() -> Result<()> {
    scenario(&["crash", "unload"], |exe, cfg, w| {
        let dir = &cfg.workspace;
        let stop = AtomicBool::new(false);
        let mut harness = codex::Harness::default();
        let (old, _) = harness.connect(exe, dir, &stop)?;
        let start = std::time::Instant::now();
        assert!(run_call(cfg, w, &old, "A", &stop).is_err());
        until(|| !old.alive())?;
        assert!(dir.join("holding").exists());
        assert!(
            start.elapsed() < std::time::Duration::from_secs(4),
            "waited for descendant EOF"
        );
        let (client, _) = harness.connect(exe, dir, &stop)?;
        assert_trace(dir, 2, 0, 1, 1, 0)?;
        run_call(cfg, w, &client, "A", &stop)?;
        // The catalog response is ordered after the fixture's thread/closed.
        harness.connect(exe, dir, &stop)?;
        run_call(cfg, w, &client, "A", &stop)?;
        assert!(!old.alive());
        assert_trace(dir, 2, 0, 3, 3, 0)
    })
}

#[test]
fn calls_after_context_boundary_start_once_then_use_the_new_warm_thread() -> Result<()> {
    scenario(&["context"], |exe, cfg, w| {
        let stop = AtomicBool::new(false);
        let mut harness = codex::Harness::default();
        let (client, _) = harness.connect(exe, &cfg.workspace, &stop)?;
        run_call(cfg, w, &client, "B", &stop)?;
        let mut next = lease("A");
        next.session_id = lease("B").session_id;
        next.call.thread = None;
        codex::execute(cfg, w, &next, &client, &stop, std::sync::Arc::new(|_| {}))?;
        next.call.thread = Some("thread-A".into());
        codex::execute(cfg, w, &next, &client, &stop, std::sync::Arc::new(|_| {}))?;
        assert_trace(&cfg.workspace, 1, 1, 1, 3, 0)
    })
}

#[test]
fn completed_turn_waits_for_heartbeat_recovery_before_its_receipt() -> Result<()> {
    let (exe, cfg) = fixture(&["activity"])?;
    let gate = cfg.workspace.join("release-A");
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let wire = wire::local(listener.local_addr()?);
    let mock = std::thread::spawn(move || -> Result<()> {
        let mut started = false;
        let mut missed = false;
        let mut recovered = false;
        let mut done = false;
        loop {
            let (stream, r) = receive(&listener, "/agent")?;
            if r["op"] == "leave" {
                respond(stream, json!({"ok":true}).to_string())?;
                ensure!(done, "missing receipt");
                return Ok(());
            }
            assert_eq!(r["id"], lease("A").call.id);
            assert_eq!(r["lease"], lease("A").lease);
            match r["op"].as_str().unwrap() {
                "started" if !started => started = true,
                "beat" if started && !missed => {
                    missed = true;
                    drop(stream);
                    std::fs::write(&gate, "")?;
                    continue;
                }
                "beat" if missed => recovered = true,
                "beat" if !started => (),
                "done" if recovered && !done => done = true,
                _ => anyhow::bail!("unexpected report: {r}"),
            }
            respond(stream, json!({"ok":true}).to_string())?;
        }
    });
    let stop = AtomicBool::new(false);
    let mut harness = codex::Harness::default();
    let (client, _) = harness.connect(&exe, &cfg.workspace, &stop)?;
    let result =
        run_call(&cfg, &wire, &client, "A", &stop).and_then(|_| wire.finish(&lease("A"), None));
    wire.leave();
    mock.join().unwrap()?;
    result?;
    drop(harness);
    assert_trace(&cfg.workspace, 1, 0, 1, 1, 0)?;
    clean_fixture(&cfg.workspace, &["activity"])
}

#[test]
fn paused_calls_interrupt_once_and_continue_same_thread() -> Result<()> {
    let (exe, cfg) = fixture(&["pause"])?;
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let wire = wire::local(listener.local_addr()?);
    let mock = std::thread::spawn(move || -> Result<()> {
        let mut phase = 0;
        let mut disconnected = false;
        loop {
            let (socket, r) = receive(&listener, "/agent")?;
            let op = r["op"].as_str().unwrap();
            if op == "leave" {
                respond(socket, json!({"ok":true}).to_string())?;
                assert_eq!(phase, 5);
                return Ok(());
            }
            assert_eq!(r["id"], lease("A").call.id);
            let mut body = json!({"ok":true});
            match (op, phase) {
                ("beat", 0) | ("beat", 3) | ("beat", 4) => (),
                ("started", 0) => {
                    assert_eq!(r["turn"], "turn-A");
                    phase = 1;
                }
                ("beat", 1) if !disconnected => {
                    // A lost response must not swallow a pause on the next beat.
                    disconnected = true;
                    drop(socket);
                    continue;
                }
                ("beat", 1) => {
                    assert_eq!(r["lease"], lease("A").lease);
                    body["pause"] = json!(true);
                    phase = 2;
                }
                ("beat", 2) => body["pause"] = json!(true),
                ("paused", 2) => {
                    assert_eq!(r["thread"], "thread-A");
                    assert_eq!(r["turn"], "turn-A");
                    phase = 3;
                }
                ("started", 3) => {
                    assert_eq!(r["turn"], "turn-A2");
                    phase = 4;
                }
                ("done", 4) => phase = 5,
                _ => panic!("unexpected {op} in {phase}"),
            }
            respond(socket, body.to_string())?;
        }
    });
    let stop = AtomicBool::new(false);
    let mut harness = codex::Harness::default();
    let (client, _) = harness.connect(&exe, &cfg.workspace, &stop)?;
    let task = lease("A");
    let err = run_call(&cfg, &wire, &client, "A", &stop).unwrap_err();
    err.downcast_ref::<codex::Suspension>()
        .expect("interrupted")
        .acknowledge(&wire, &task)?;
    let mut next = task.clone();
    next.resume = true;
    next.lease = "new-lease".into();
    let (_, usage) = codex::execute(
        &cfg,
        &wire,
        &next,
        &client,
        &stop,
        std::sync::Arc::new(|_| {}),
    )?;
    wire.finish(&next, usage)?;
    wire.leave();
    mock.join().unwrap()?;
    assert_trace(&cfg.workspace, 1, 0, 1, 2, 1)?;
    drop(harness);
    clean_fixture(&cfg.workspace, &["pause"])
}

// Exercise the real headless entry point, including login check, worker and signals.
// The two addresses below are loopback only. No user settings or Codex login are read.
#[cfg(target_os = "linux")]
#[test]
fn linux_service_calls_use_the_configured_server_and_leave_on_sigterm() -> Result<()> {
    use std::{
        fs,
        os::unix::{
            fs::{DirBuilderExt, chown},
            process::CommandExt,
        },
        time::{Duration, Instant},
    };
    let (mock, cfg) = fixture(&[])?;
    let home = cfg.workspace.clone();
    let ws = home.join(".local/share/rewire-agent/workspace");
    fs::DirBuilder::new()
        .mode(0o700)
        .recursive(true)
        .create(&ws)?;
    let mcps = home.join(".config/rewire-agent");
    fs::create_dir_all(&mcps)?;
    fs::write(
        mcps.join("mcp.json"),
        r#"{"mcpServers":{"lab":{"command":"local-fixture","args":["a b"]},"docs":{"url":"https://example.org/mcp","headers":{"X-Api":"${FIXTURE_KEY}"}}}}"#,
    )?;
    let exe = ws.join("codex");
    fs::copy(&mock, &exe)?;
    let agent = std::env::var_os("REWIRE_TEST_AGENT")
        .unwrap_or_else(|| env!("CARGO_BIN_EXE_rewire-agent-linux").into());
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let endpoint = listener.local_addr()?.to_string();
    let root = unsafe { libc::geteuid() } == 0;
    if root {
        for path in ws.ancestors().take_while(|p| p.starts_with(&home)) {
            chown(path, Some(1000), Some(1000))?;
        }
    }
    let command = |arg: &str| {
        let mut c = Command::new(&agent);
        c.arg(arg)
            .current_dir(&home)
            .env_clear()
            .env("HOME", &home)
            .env("PATH", "/bin:/usr/bin")
            .env("REWIRE_CODEX", &exe)
            .env("REWIRE_ENDPOINT", &endpoint)
            .env("REWIRE_NAME", "LinuxFixture")
            .env("FIXTURE_KEY", "fixture-secret")
            .env("REWIRE_TEST_MCP", format!("http://{endpoint}/mcp"));
        if root {
            c.uid(1000).gid(1000);
        }
        c
    };
    assert!(command("--check").status()?.success());
    assert!(!ws.join("AGENTS.md").exists());
    struct Guard(std::process::Child);
    impl Drop for Guard {
        fn drop(&mut self) {
            let _ = self.0.kill();
            let _ = self.0.wait();
        }
    }
    let mut agent = Guard(command("run").spawn()?);
    let pid = agent.0.id() as libc::pid_t;
    listener.set_nonblocking(true)?;
    let deadline = Instant::now() + Duration::from_secs(25);
    let mut packet = |path| -> Result<(std::net::TcpStream, Value)> {
        while Instant::now() < deadline {
            ensure!(agent.0.try_wait()?.is_none(), "agent exited before {path}");
            match receive(&listener, path) {
                Err(e)
                    if e.downcast_ref::<std::io::Error>()
                        .is_some_and(|v| v.kind() == std::io::ErrorKind::WouldBlock) =>
                {
                    std::thread::sleep(Duration::from_millis(10))
                }
                result => return result,
            }
        }
        anyhow::bail!("node timed out waiting for {path}")
    };
    let (s, p) = packet("/mcp")?;
    assert_eq!(p["params"]["arguments"]["code"], "1 + 1");
    respond(
        s,
        json!({"result":{"isError":false,"content":[{"text":"2"}]}}).to_string(),
    )?;
    let mut sent = false;
    let mut acknowledged = false;
    let mut done = false;
    let mut ready = false;
    let mut host_received = false;
    let mut waiting = false;
    loop {
        let (s, p) = packet("/agent")?;
        assert_eq!(p["agent"], "LinuxFixture");
        for local in [
            "fixture-secret",
            "local-fixture",
            "example.org",
            "mcpServers",
        ] {
            assert!(!p.to_string().contains(local));
        }
        let op = p["op"].as_str().unwrap();
        let mut response = json!({"ok":true});
        match op {
            "hello" => {
                assert_eq!(p["machine"].as_str().unwrap().len(), 64);
                assert_eq!(p["version"], env!("CARGO_PKG_VERSION"));
                assert_eq!(p["hostVersion"], 1);
                ready = p["ready"] == true;
                response["executionVersion"] = json!(1);
                response["protocol"] = json!("object-v1");
            }
            "take" if !host_received => {
                // No user turn has started. The first sample may precede
                // the asynchronous account lookup.
                if !waiting {
                    response["hostSample"] = json!(true);
                    waiting = true;
                }
                std::thread::sleep(Duration::from_millis(20));
            }
            "host-send" => {
                assert!(waiting && !sent);
                waiting = false;
                let frame: rewire_core::host::Frame = serde_json::from_value(p["frame"].clone())?;
                assert_eq!(frame.os, rewire_core::host::System::Linux);
                assert!(frame.memory.unwrap().1 > 0);
                assert!(!p.to_string().contains("fixture@example.test"));
                assert!(!p.to_string().contains("workspace-private"));
                if frame.quota.state != rewire_core::host::Source::Loading {
                    assert_eq!(frame.quota.remaining, Some(68));
                    assert_eq!(frame.quota.reset, Some(2099999999));
                    assert_eq!(frame.quota.tag.unwrap().len(), 8);
                    host_received = true;
                }
            }
            "take" if !sent => {
                assert!(ready);
                sent = true;
                response = json!({"ok":true,"call":{"id":"11111111-1111-4111-8111-111111111111","protocol":"object-v1","agent":"LinuxFixture","thread":null},"lease":"token","sessionId":"s1","execution":test_settings(false)});
            }
            "take" => std::thread::sleep(Duration::from_millis(20)),
            "started" => {
                assert_eq!(p["thread"], "thread-A");
                acknowledged = true;
            }
            "beat" => (),
            "done" => {
                assert!(acknowledged && !done);
                done = true;
                let rc = unsafe { libc::kill(pid, libc::SIGTERM) };
                assert_eq!(rc, 0);
            }
            "leave" => {
                assert!(done);
            }
            _ => anyhow::bail!("unexpected operation: {op}"),
        }
        respond(s, response.to_string())?;
        if op == "leave" {
            break;
        }
    }
    assert!(agent.0.wait()?.success());
    assert!(ws.join("AGENTS.md").is_file());
    assert!(host_received);
    assert_eq!(
        fs::read_to_string(ws.join("trace"))?
            .matches("account/rateLimits/read")
            .count(),
        1
    );
    assert_eq!(
        fs::read_to_string(ws.join("trace"))?
            .matches("turn/start")
            .count(),
        1
    );
    fs::remove_dir_all(home)?;
    Ok(())
}
