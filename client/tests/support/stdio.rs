//! Stand-alone stdio peer compiled by protocol.rs. No account or model traffic.
//! A single invocation accepts multiple threads and interleaved turns.
use std::{
    fs,
    io::{self, BufRead, Write},
    time::{Duration, Instant},
};
const A: &str = "11111111-1111-4111-8111-111111111111";
const B: &str = "22222222-2222-4222-8222-222222222222";
fn out(line: &str) {
    println!("{line}");
    io::stdout().flush().unwrap();
}
fn id(s: &str) -> u64 {
    s.split_once("\"id\":")
        .unwrap()
        .1
        .split(',')
        .next()
        .unwrap()
        .parse()
        .unwrap()
}
fn reply(s: &str, result: &str) {
    out(&format!(r#"{{"id":{},"result":{result}}}"#, id(s)));
}
fn wait(path: &str) {
    let start = Instant::now();
    let limit = if std::path::Path::new("heartbeat").is_file() {
        22
    } else {
        8
    };
    while !std::path::Path::new(path).exists() {
        assert!(
            start.elapsed() < Duration::from_secs(limit),
            "timeout waiting for {path}"
        );
        std::thread::sleep(Duration::from_millis(10));
    }
}
fn end(thread: &str, turn: &str, status: &str) {
    out(&format!(
        r#"{{"method":"turn/completed","params":{{"threadId":"thread-{thread}","turn":{{"id":"turn-{turn}","status":"{status}"}}}}}}"#
    ));
}
fn check(s: &str, fast: bool, effort_key: &str) {
    let (model, effort, tier) = settings(fast);
    for (k, v) in [
        ("model", model),
        (effort_key, effort),
        ("serviceTier", tier),
        ("approvalPolicy", "never"),
    ] {
        assert!(s.contains(&format!("\"{k}\":\"{v}\"")), "missing {k}={v}");
    }
}
fn settings(fast: bool) -> (&'static str, &'static str, &'static str) {
    if fast {
        ("gpt-6.2-sol", "xhigh", "priority")
    } else {
        ("gpt-6.3-astra", "high", "default")
    }
}
fn main() {
    if std::env::args().nth(1).as_deref() == Some("--hold-pipe") {
        fs::write("holding", "").unwrap();
        std::thread::sleep(Duration::from_secs(9));
        return;
    }
    if std::env::args()
        .skip(1)
        .eq(["login", "status"].map(str::to_string))
    {
        return;
    }
    let cwd = std::env::current_dir().unwrap();
    assert_eq!(cwd, std::env::current_exe().unwrap().parent().unwrap());
    let encoded = cwd.to_str().unwrap().replace('\\', "\\\\");
    let mode = |m: &str| cwd.join(m).is_file();
    let parallel = mode("parallel");
    let crash = mode("crash");
    let mut log = fs::OpenOptions::new()
        .append(true)
        .create(true)
        .open("trace")
        .unwrap();
    writeln!(log, "pid {}", std::process::id()).unwrap();
    let mut input = io::stdin().lock().lines().map(|s| s.unwrap());
    let hello = input.next().unwrap();
    assert!(hello.contains("\"method\":\"initialize\""));
    reply(&hello, "{}");
    assert!(input.next().unwrap().contains("\"method\":\"initialized\""));
    let mut turns = 0;
    let mut opens = 0;
    let mut first = None;
    for msg in input {
        let method = msg
            .split_once("\"method\":\"")
            .unwrap()
            .1
            .split('"')
            .next()
            .unwrap();
        writeln!(log, "{method}").unwrap();
        let key = if msg.contains("\"threadId\":\"thread-B\"") {
            "B"
        } else {
            "A"
        };
        if matches!(method, "thread/start" | "thread/resume" | "turn/start") {
            for name in [
                "developerInstructions",
                "developer_instructions",
                "baseInstructions",
                "base_instructions",
                "model_instructions_file",
                "instructions",
            ] {
                assert!(
                    !msg.contains(&format!(r#""{name}":"#)),
                    "{method} sent {name}"
                );
            }
            assert!(!msg.contains("REWIRE_AGENTS_EDIT") && !msg.contains("Never save or quit"));
        }
        match method {
            "account/read" => {
                assert!(msg.contains("\"refreshToken\":false"));
                reply(
                    &msg,
                    r#"{"account":{"type":"chatgpt","email":"fixture@example.test"}}"#,
                );
            }
            "account/rateLimits/read" => {
                reply(
                    &msg,
                    r#"{"accountId":"workspace-private","rateLimits":{"limitId":"codex","primary":{"windowDurationMins":10080,"usedPercent":32,"resetsAt":2099999999}}}"#,
                );
            }
            "model/list" => {
                reply(
                    &msg,
                    r#"{"data":[{"model":"gpt-6.3-astra","supportedReasoningEfforts":[{"reasoningEffort":"high"}]},{"model":"gpt-6.2-sol","supportedReasoningEfforts":[{"reasoningEffort":"xhigh"}],"additionalSpeedTiers":["fast"]}]}"#,
                );
            }
            "thread/resume" | "thread/start" => {
                opens += 1;
                assert!(msg.contains(&format!("\"cwd\":\"{encoded}\"")));
                assert!(msg.contains("\"sandbox\":\"danger-full-access\""));
                assert!(msg.contains("rewire_eval") && msg.contains("mcp_servers"));
                if let Ok(expected) = std::env::var("REWIRE_TEST_MCP") {
                    assert!(msg.contains(&expected), "wrong MCP endpoint");
                    assert!(msg.contains(r#""required":true"#));
                    assert!(
                        msg.contains(r#""command":"local-fixture""#)
                            && msg.contains(r#""args":["a b"]"#)
                    );
                    assert!(msg.contains(r#""http_headers":{"X-Api":"fixture-secret"}"#));
                }
                assert!(!msg.contains("Rewire call:") && !msg.contains("object-v1"));
                assert!(
                    !msg.contains("imagePath")
                        && !msg.contains(".image")
                        && !msg.replace(&encoded, "").contains("/home/")
                );
                if method == "thread/resume" {
                    assert!(msg.contains(&format!(r#""threadId":"thread-{key}""#)));
                    assert!(msg.contains("\"excludeTurns\":true"));
                } else {
                    assert!(key == "A" && opens == if mode("context") { 2 } else { 1 } && !parallel)
                }
                let fast = key == "B";
                check(&msg, fast, "model_reasoning_effort");
                let (model, effort, tier) = settings(fast);
                let response = format!(
                    r#"{{"model":"{model}","reasoningEffort":"{effort}","serviceTier":"{tier}","approvalPolicy":"never","sandbox":{{"type":"dangerFullAccess"}},"thread":{{"id":"thread-{key}"}}}}"#
                );
                if mode("reverse") && opens == 1 {
                    first = Some((msg, response));
                    continue;
                }
                reply(&msg, &response);
                if let Some((a, b)) = first.take() {
                    reply(&a, &b)
                }
            }
            "turn/start" => {
                turns += 1;
                let repeated =
                    !parallel && !mode("unload") && !crash && !mode("reverse") && !mode("context");
                let fast = key == "B" || (repeated && turns == 2 && !mode("pause"));
                check(&msg, fast, "effort");
                assert!(msg.contains("\"sandboxPolicy\":{\"type\":\"dangerFullAccess\"}"));
                let call = if fast { B } else { A };
                let expected =
                    format!(r#""input":[{{"text":"Rewire call: {call}","type":"text"}}]"#);
                if mode("pause") && turns == 2 {
                    assert!(msg.contains(r#""input":[{"text":"继续","type":"text"}]"#));
                    assert!(!msg.contains("Rewire call: ") && opens == 1);
                } else {
                    assert!(msg.contains(&expected) && !msg.contains("中文测试"));
                }
                assert!(msg.contains(&format!(r#""threadId":"thread-{key}""#)));
                let turn = if repeated && turns == 2 { "A2" } else { key };
                out(&format!(
                    r#"{{"method":"turn/started","params":{{"threadId":"thread-{key}","turn":{{"id":"turn-{turn}"}}}}}}"#
                ));
                if mode("late") && key == "A" {
                    fs::write("sent", "").unwrap();
                    wait("allow-reply");
                }
                let ack = format!(r#"{{"turn":{{"id":"turn-{turn}"}}}}"#);
                // Deliberately exercise notifications arriving before turn/start replies.
                if mode("pause") {
                    reply(&msg, &ack);
                    if turns == 2 {
                        end(key, "A", "interrupted");
                        end(key, turn, "completed");
                    }
                    continue;
                }
                if parallel || mode("reverse") {
                    reply(&msg, &ack);
                    out(&format!(
                        r#"{{"method":"item/completed","params":{{"threadId":"thread-{key}","turnId":"turn-{turn}","item":{{"type":"mcpToolCall","id":"shared","tool":"tool_{key}","status":"completed"}}}}}}"#
                    ));
                    if mode("reverse") {
                        end(key, turn, "completed");
                        continue;
                    }
                    if key == "B" {
                        if mode("interrupt") {
                            fs::write("running-B", "").unwrap();
                            continue;
                        }
                        end("B", "B", "completed");
                        if !mode("late") {
                            wait("release-A");
                            end("A", "A", "completed");
                        }
                    }
                    continue;
                }
                if mode("context") {
                    reply(&msg, &ack);
                    end(key, turn, "completed");
                    continue;
                }
                if crash {
                    reply(&msg, &ack);
                    fs::remove_file("crash").unwrap();
                    // Simulate a subprocess which inherited the App Server's stdout.
                    // The host must notice the process exit without waiting for EOF.
                    let _holder = std::process::Command::new(std::env::current_exe().unwrap())
                        .arg("--hold-pipe")
                        .stdout(std::process::Stdio::inherit())
                        .spawn()
                        .unwrap();
                    wait("holding");
                    return;
                }
                if mode("unload") {
                    reply(&msg, &ack);
                    // A late event from an unrelated turn may never complete this one.
                    end(key, "stale", "failed");
                    end(key, turn, "completed");
                    out(r#"{"method":"thread/closed","params":{"threadId":"thread-A"}}"#);
                    continue;
                }
                assert_eq!(opens, 1, "warm turn reopened its thread");
                if turns == 2 {
                    reply(&msg, &ack);
                    end("A", "A", "failed");
                }
                out(
                    r#"{"method":"item/completed","params":{"threadId":"thread-X","turnId":"turn-A","item":{"id":"old","type":"webSearch"}}}"#,
                );
                out(
                    r#"{"method":"item/started","params":{"threadId":"thread-A","turnId":"turn-X","item":{"id":"old2","type":"webSearch"}}}"#,
                );
                for ev in [
                    r#"{"method":"item/started","params":{"threadId":"thread-A","turnId":"turn-A","item":{"type":"commandExecution","id":"read","command":"ignored"}}}"#,
                    r#"{"method":"item/completed","params":{"threadId":"thread-A","turnId":"turn-A","item":{"type":"commandExecution","id":"read","status":"completed","commandActions":[{"type":"read","name":"PRIVATE_ACTIVITY.md"}]}}}"#,
                    r#"{"method":"item/completed","params":{"threadId":"thread-A","turnId":"turn-A","item":{"type":"agentMessage","id":"progress","phase":"commentary","text":"正在执行"}}}"#,
                ] {
                    out(&ev.replace("turn-A", &format!("turn-{turn}")))
                }
                if mode("activity") {
                    reply(&msg, &ack);
                    wait("release-A");
                    end(key, turn, "completed");
                    continue;
                }
                if turns == 1 {
                    out(
                        r#"{"method":"item/completed","params":{"threadId":"thread-A","turnId":"turn-A","item":{"type":"agentMessage","phase":"final_answer","text":"测试通过"}}}"#,
                    );
                }
                end("A", turn, "completed");
                if turns == 1 {
                    reply(&msg, &ack)
                }
            }
            "turn/interrupt" => {
                assert!(
                    msg.contains("\"threadId\":\"thread-A\"")
                        && msg.contains("\"turnId\":\"turn-A\"")
                );
                reply(&msg, "{}");
                end("A", "A", "interrupted");
                fs::write("cancelled", "").unwrap();
                if mode("interrupt") {
                    end("B", "B", "completed");
                }
            }
            _ => panic!("unexpected method {method}"),
        }
    }
}
