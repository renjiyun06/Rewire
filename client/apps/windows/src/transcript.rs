//! Read the visible conversation from the selected local Codex rollout.
//! Rollouts are never resumed, rewritten, copied or sent to the relay here.
use crate::agent::{Event, Notify};
use crate::message_time::MessageTime;
use serde_json::Value;
use std::{
    fs::{self, File},
    io::{self, BufRead, BufReader, Read, Seek, SeekFrom},
    path::{Path, PathBuf},
    sync::{Arc, Mutex, mpsc},
    thread,
    time::{Duration, SystemTime},
};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Kind {
    Input,
    Commentary,
    Reply,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Entry {
    pub at: MessageTime,
    pub kind: Kind,
    pub text: String,
}

impl Entry {
    pub fn call_id(&self) -> Option<&str> {
        (self.kind == Kind::Input).then_some(())?;
        self.text
            .strip_prefix("Rewire call: ")
            .filter(|s| valid_id(s))
    }
}

#[derive(Clone, Debug, PartialEq)]
pub enum Snapshot {
    Missing,
    Unavailable,
    Messages(Vec<Arc<Entry>>),
}

fn valid_id(id: &str) -> bool {
    id.len() == 36 && uuid::Uuid::try_parse(id).is_ok()
}

fn join_text(content: &Value) -> Option<String> {
    let parts = content.as_array()?;
    let mut out = String::new();
    for part in parts {
        if !matches!(
            part["type"].as_str(),
            Some("input_text" | "output_text" | "text" | "Text")
        ) {
            continue;
        }
        if let Some(text) = part["text"].as_str() {
            if !out.is_empty() {
                out.push('\n');
            }
            out.push_str(text);
        }
    }
    Some(out)
}

// A single displayed message can appear both as a completed item and
// as a response_item. Legacy recordings also have user/agent_message.
// Pair occurrences, not distinct strings: two identical replies are valid.
#[derive(Default)]
struct Messages {
    rows: Vec<Arc<Entry>>,
    sources: Vec<u8>,
    start: usize,
}
impl Messages {
    fn push(&mut self, row: &Value) {
        let p = &row["payload"];
        let (source, item, role) = match (row["type"].as_str(), p["type"].as_str()) {
            (Some("event_msg"), Some("task_started")) => {
                self.start = self.rows.len();
                self.sources.clear();
                return;
            }
            (Some("event_msg"), Some("item_completed")) => {
                let i = &p["item"];
                match i["type"].as_str() {
                    Some("UserMessage" | "userMessage") => (1, i, "user"),
                    Some("AgentMessage" | "agentMessage") => (1, i, "assistant"),
                    _ => return,
                }
            }
            (Some("response_item"), Some("message")) => (2, p, p["role"].as_str().unwrap_or("")),
            (Some("event_msg"), Some("user_message")) => (4, p, "user"),
            (Some("event_msg"), Some("agent_message")) => (4, p, "assistant"),
            _ => return,
        };
        let kind = match (role, item["phase"].as_str()) {
            ("user", _) => Kind::Input,
            ("assistant", Some("commentary")) => Kind::Commentary,
            ("assistant", None | Some("final_answer" | "finalAnswer")) => Kind::Reply,
            _ => return,
        };
        let Some(text) = join_text(&item["content"]).or_else(|| {
            item["message"]
                .as_str()
                .or_else(|| item["text"].as_str())
                .map(str::to_owned)
        }) else {
            return;
        };
        let text = text.trim();
        if text.is_empty() {
            return;
        }
        // Raw model input includes synthetic user-role instructions. Rewire's
        // ordinary path sends only a call notification or a resume signal.
        if kind == Kind::Input
            && (text.starts_with("# AGENTS.md")
                || text.starts_with("<environment_context>")
                || text.starts_with("<permissions instructions>")
                || text.starts_with("<INSTRUCTIONS>")
                || (source == 2 && text != "继续" && !text.starts_with("Rewire call: ")))
        {
            return;
        }
        for (entry, flags) in self.rows[self.start..]
            .iter_mut()
            .zip(&mut self.sources)
            .rev()
        {
            if *flags & source == 0
                && entry.text == text
                && (entry.kind == kind || (entry.kind != Kind::Input && kind != Kind::Input))
            {
                if entry.at.label().is_none() {
                    Arc::make_mut(entry).at = MessageTime::from_record(row);
                }
                *flags |= source;
                return;
            }
        }
        self.rows.push(Arc::new(Entry {
            at: MessageTime::from_record(row),
            kind,
            text: text.to_owned(),
        }));
        self.sources.push(source);
    }
}

fn codex_home() -> Option<PathBuf> {
    std::env::var_os("CODEX_HOME")
        .filter(|s| !s.is_empty())
        .map(PathBuf::from)
        .or_else(|| std::env::var_os("USERPROFILE").map(|s| PathBuf::from(s).join(".codex")))
}

fn plain(meta: &fs::Metadata) -> bool {
    #[cfg(windows)]
    {
        use std::os::windows::fs::MetadataExt;
        if meta.file_attributes() & 0x400 != 0 {
            return false;
        }
    }
    !meta.is_symlink()
}

// Search only the daily session layout and the flat archive. Never let
// a value received from the network act as a path or follow junctions.
fn find(dir: &Path, depth: usize, suffix: &str) -> Option<PathBuf> {
    let meta = fs::symlink_metadata(dir).ok()?;
    if !plain(&meta) || !meta.is_dir() {
        return None;
    }
    let mut dirs = Vec::new();
    for entry in fs::read_dir(dir).ok()?.flatten() {
        let name = entry.file_name();
        let Some(name) = name.to_str() else { continue };
        if depth == 0 {
            if name.starts_with("rollout-")
                && name.ends_with(suffix)
                && entry.metadata().is_ok_and(|m| m.is_file() && plain(&m))
            {
                return Some(entry.path());
            }
        } else if name.len() == if depth == 3 { 4 } else { 2 }
            && name.bytes().all(|c| c.is_ascii_digit())
        {
            dirs.push(entry.path());
        }
    }
    dirs.sort_unstable();
    dirs.iter()
        .rev()
        .find_map(|path| find(path, depth - 1, suffix))
}

fn locate(home: &Path, id: &str) -> Option<PathBuf> {
    if !valid_id(id) {
        return None;
    }
    let suffix = format!("-{id}.jsonl");
    find(&home.join("sessions"), 3, &suffix)
        .or_else(|| find(&home.join("archived_sessions"), 0, &suffix))
}

// The status bar is independent of the activity drawer. Read only the header
// and a bounded buffer at a time from the tail, never build a transcript here.
#[derive(Default)]
pub struct UsageTail {
    id: String,
    workspace: PathBuf,
    path: Option<PathBuf>,
    stamp: Option<(u64, Option<SystemTime>, Option<SystemTime>)>,
    sample: Option<crate::wire::Usage>,
}
impl UsageTail {
    pub fn current(&mut self, id: &str, workspace: &Path) -> Option<crate::wire::Usage> {
        self.poll(&codex_home()?, id, workspace)
    }
    fn poll(&mut self, home: &Path, id: &str, workspace: &Path) -> Option<crate::wire::Usage> {
        if self.id != id || self.path.is_none() || self.workspace != workspace {
            *self = Self {
                id: id.into(),
                path: locate(home, id),
                workspace: workspace.to_owned(),
                ..Self::default()
            };
        }
        let path = self.path.as_ref()?;
        let Ok(meta) = fs::symlink_metadata(path) else {
            *self = Self::default();
            return None;
        };
        if !meta.is_file() || !plain(&meta) {
            return None;
        }
        let stamp = (meta.len(), meta.created().ok(), meta.modified().ok());
        if self.stamp == Some(stamp) {
            return self.sample;
        }
        let mut file = File::open(path).ok()?;
        let mut head = Vec::new();
        BufReader::new((&mut file).take(8 * 1024 * 1024))
            .read_until(b'\n', &mut head)
            .ok()?;
        let row: Value = serde_json::from_slice(&head).ok()?;
        if !matches_header(&row, id, workspace) {
            return None;
        }
        let prev = self.stamp.filter(|old| old.0 < stamp.0 && old.1 == stamp.1);
        // An append can finish a partial line. Include a full line of overlap.
        let start = prev
            .map_or(0, |old| old.0.saturating_sub(65536))
            .max(head.len() as u64);
        self.sample = last_usage(&mut file, start, stamp.0)
            .ok()?
            .or(prev.and(self.sample));
        self.stamp = Some(stamp);
        self.sample
    }
}
fn matches_header(head: &Value, id: &str, workspace: &Path) -> bool {
    head["type"] == "session_meta"
        && head["payload"]["id"] == id
        && head["payload"]["cwd"]
            .as_str()
            .is_some_and(|cwd| Path::new(cwd) == workspace)
}
fn last_usage(file: &mut File, start: u64, mut end: u64) -> io::Result<Option<crate::wire::Usage>> {
    const BLOCK: usize = 65536;
    let mut buf = vec![0; BLOCK * 2];
    let mut carry = 0;
    while end > start {
        let n = (end - start).min(BLOCK as u64) as usize;
        end -= n as u64;
        file.seek(SeekFrom::Start(end))?;
        file.read_exact(&mut buf[BLOCK - n..BLOCK])?;
        let data = &buf[BLOCK - n..BLOCK + carry];
        let mut lines = data.rsplit(|b| *b == b'\n').peekable();
        lines.next(); // incomplete tail
        while let Some(line) = lines.next() {
            if end != start && lines.peek().is_none() {
                break;
            }
            if line.len() <= BLOCK
                && line.windows(13).any(|v| v == b"\"token_count\"")
                && let Ok(row) = serde_json::from_slice::<Value>(line)
                && row["type"] == "event_msg"
                && row["payload"]["type"] == "token_count"
            {
                let info = &row["payload"]["info"];
                if let (Some(used), Some(window)) = (
                    info["last_token_usage"]["total_tokens"].as_u64(),
                    info["model_context_window"].as_u64(),
                ) && let Some(u) = crate::wire::Usage::new(used, window)
                {
                    return Ok(Some(u));
                }
            }
        }
        // Keep the start of this block for a record spanning a boundary.
        carry = n;
        buf.copy_within(BLOCK - n..BLOCK, BLOCK);
    }
    Ok(None)
}

#[derive(Default)]
struct Tail {
    path: Option<PathBuf>,
    created: Option<SystemTime>,
    modified: Option<SystemTime>,
    offset: u64,
    messages: Messages,
}

impl Tail {
    fn poll(&mut self, home: &Path, id: &str, workspace: &Path) -> Snapshot {
        if self.path.is_none() {
            self.path = locate(home, id);
        }
        let Some(path) = self.path.clone() else {
            return Snapshot::Missing;
        };
        if self.read(&path, id, workspace).is_err() {
            *self = Self::default();
            return Snapshot::Unavailable;
        }
        Snapshot::Messages(self.messages.rows.clone())
    }
    fn read(&mut self, path: &Path, id: &str, workspace: &Path) -> io::Result<()> {
        let meta = fs::symlink_metadata(path)?;
        if !meta.is_file() || !plain(&meta) {
            return Err(io::ErrorKind::InvalidData.into());
        }
        let mut file = File::open(path)?;
        let meta = file.metadata()?;
        let created = meta.created().ok();
        let modified = meta.modified().ok();
        if self.created != created
            || meta.len() < self.offset
            || (self.offset == meta.len() && self.modified != modified)
        {
            self.messages = Messages::default();
            self.offset = 0;
        }
        self.created = created;
        self.modified = modified;
        if self.offset == meta.len() {
            return Ok(());
        }
        file.seek(SeekFrom::Start(self.offset))?;
        let mut reader = BufReader::with_capacity(65536, file);
        let mut line = Vec::new();
        // Keep partial UTF-8 and JSON at EOF for the next poll. A large tool
        // result need not be buffered just to find the next message.
        const LIMIT: usize = 8 * 1024 * 1024;
        let mut size = 0;
        loop {
            let buf = reader.fill_buf()?;
            if buf.is_empty() {
                break;
            }
            let end = buf.iter().position(|c| *c == b'\n');
            let take = end.map_or(buf.len(), |n| n + 1);
            size += take;
            if size <= LIMIT {
                line.extend_from_slice(&buf[..take]);
            }
            reader.consume(take);
            if end.is_none() {
                continue;
            }
            let row = if size <= LIMIT {
                serde_json::from_slice::<Value>(&line).ok()
            } else {
                None
            };
            if self.offset == 0 {
                let Some(head) = row.as_ref() else {
                    return Err(io::ErrorKind::InvalidData.into());
                };
                if !matches_header(head, id, workspace) {
                    return Err(io::ErrorKind::InvalidData.into());
                }
            } else if let Some(row) = row {
                self.messages.push(&row);
            }
            self.offset += size as u64;
            line.clear();
            size = 0;
        }
        Ok(())
    }
}

struct Target {
    generation: u64,
    thread: String,
    workspace: PathBuf,
}

// One off-UI reader, alive but blocked on the channel while the panel is
// closed. Rapid switches discard superseded targets, including delayed reads.
#[derive(Default)]
pub struct Watcher(Mutex<Option<mpsc::Sender<Option<Target>>>>);
impl Watcher {
    pub fn start(&self, notify: Notify) {
        let (tx, rx) = mpsc::channel::<Option<Target>>();
        *self.0.lock().unwrap() = Some(tx);
        thread::spawn(move || {
            let home = codex_home();
            let mut next = rx.recv();
            while let Ok(mut request) = next {
                while let Ok(newer) = rx.try_recv() {
                    request = newer;
                }
                let Some(target) = request else {
                    next = rx.recv();
                    continue;
                };
                let mut tail = Tail::default();
                let mut last = None;
                loop {
                    let snapshot = home.as_ref().map_or(Snapshot::Unavailable, |home| {
                        tail.poll(home, &target.thread, &target.workspace)
                    });
                    let delay = match &snapshot {
                        Snapshot::Messages(_) => Duration::from_millis(650),
                        _ => Duration::from_secs(3),
                    };
                    if last.as_ref() != Some(&snapshot) {
                        last = Some(snapshot.clone());
                        notify(Event::Transcript(target.generation, snapshot));
                    }
                    match rx.recv_timeout(delay) {
                        Ok(change) => {
                            next = Ok(change);
                            break;
                        }
                        Err(mpsc::RecvTimeoutError::Timeout) => {}
                        Err(mpsc::RecvTimeoutError::Disconnected) => return,
                    }
                }
            }
        });
    }
    pub fn set(&self, generation: u64, thread: Option<&str>, workspace: &Path) {
        if let Some(tx) = self.0.lock().unwrap().as_ref() {
            let _ = tx.send(thread.map(|id| Target {
                generation,
                thread: id.to_owned(),
                workspace: workspace.to_owned(),
            }));
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;
    use std::io::Write;
    const ID: &str = "01a29999-1111-7777-9999-000000000099";
    #[test]
    fn duplicate_trace_entry_can_supply_a_missing_time_without_overwriting_it() {
        let mut msgs = Messages::default();
        msgs.push(&json!({"type":"event_msg","payload":{"type":"agent_message","message":"ok"}}));
        msgs.push(&json!({"type":"response_item","timestamp":"2026-12-24T09:38:44.020Z","payload":{"type":"message","role":"assistant","content":[{"type":"output_text","text":"ok"}]}}));
        msgs.push(&json!({"type":"event_msg","timestamp":"2026-12-24T09:40:22Z","payload":{"type":"item_completed","item":{"type":"AgentMessage","text":"ok"}}}));
        assert_eq!(msgs.rows.len(), 1);
        assert_eq!(msgs.rows[0].at, MessageTime::from_seconds(1798105124));
    }
    #[test]
    fn context_usage_follows_last_complete_sample_for_this_thread_only() {
        let home = std::env::temp_dir().join(format!("rewire-usage-{}", uuid::Uuid::new_v4()));
        let dir = home.join("archived_sessions");
        fs::create_dir_all(&dir).unwrap();
        let path = dir.join(format!("rollout-test-{ID}.jsonl"));
        let mut reader = UsageTail::default();
        let header = json!({"type":"session_meta","payload":{"id":ID,"cwd":home}});
        let count = |n| {
            json!({"type":"event_msg","payload":{"type":"token_count","info":{"last_token_usage":{"total_tokens":n},
            "total_token_usage":{"total_tokens":900000},"model_context_window":258400}}})
        };
        let junk = "x".repeat(65500);
        fs::write(
            &path,
            format!(
                "{header}\n{}\n{}\n{junk}\n{}\n",
                count(1),
                count(24499),
                json!({"type":"event_msg","payload":{"type":"token_count","info":null}})
            ),
        )
        .unwrap();
        let value = crate::wire::Usage::new(24499, 258400);
        assert_eq!(reader.poll(&home, ID, &home), value);
        assert_eq!(reader.poll(&home, ID, &home.join("wrong")), None);
        let mut file = fs::OpenOptions::new().append(true).open(&path).unwrap();
        write!(file, "{}", count(42)).unwrap();
        assert_eq!(reader.poll(&home, ID, &home), value);
        writeln!(file).unwrap();
        drop(file);
        assert_eq!(
            reader.poll(&home, ID, &home),
            crate::wire::Usage::new(42, 258400)
        );
        assert_eq!(reader.poll(&home, "different", &home), None);
        fs::write(&path, format!("{header}\n")).unwrap();
        assert_eq!(reader.poll(&home, ID, &home), None);
        fs::remove_file(path).unwrap();
        fs::remove_dir(dir).unwrap();
        fs::remove_dir(home).unwrap();
    }

    #[test]
    fn paired_sources_filter_internals_and_keep_identical_replies() {
        let mut m = Messages::default();
        for _ in 0..2 {
            for row in [
                json!({"type":"event_msg","payload":{"type":"task_started"}}),
                json!({"type":"response_item","payload":{"type":"message","role":"developer","content":[{"type":"input_text","text":"hidden"}]}}),
                json!({"type":"response_item","payload":{"type":"message","role":"user","content":[{"type":"input_text","text":"# AGENTS.md instructions..."}]}}),
                json!({"type":"response_item","payload":{"type":"message","role":"user","content":[{"type":"input_text","text":format!("Rewire call: {ID}")}]}}),
                json!({"type":"event_msg","payload":{"type":"item_completed","item":{"type":"UserMessage","content":[{"type":"text","text":format!("Rewire call: {ID}")}]}}}),
                json!({"type":"event_msg","payload":{"type":"item_completed","item":{"type":"AgentMessage","content":[{"type":"Text","text":"第一行\n第二行"}],"phase":"commentary"}}}),
                json!({"type":"response_item","payload":{"type":"message","role":"assistant","phase":"commentary","content":[{"type":"output_text","text":"第一行\n第二行"}]}}),
                json!({"type":"event_msg","payload":{"type":"item_completed","item":{"type":"McpToolCall","text":"hidden"}}}),
                json!({"type":"response_item","payload":{"type":"custom_tool_call_output","output":"hidden"}}),
                json!({"type":"response_item","payload":{"type":"reasoning","text":"hidden"}}),
                json!({"type":"response_item","payload":{"type":"message","role":"assistant","phase":"final_answer","content":[{"type":"output_text","text":"已交回"}]}}),
                json!({"type":"event_msg","payload":{"type":"agent_message","message":"已交回"}}),
                json!({"type":"event_msg","payload":{"type":"task_complete","last_agent_message":"已交回"}}),
            ] {
                m.push(&row);
            }
        }
        assert_eq!(m.rows.len(), 6);
        assert_eq!(m.rows[0].call_id(), Some(ID));
        assert_eq!(m.rows[1].kind, Kind::Commentary);
        assert_eq!(m.rows[1].text, "第一行\n第二行");
        assert_eq!(m.rows[2].kind, Kind::Reply);
        assert_eq!(m.rows[..3], m.rows[3..]);
    }

    #[test]
    #[ignore = "read-only probe of an explicitly selected local Rewire thread"]
    fn local_transcript_probe() {
        let Ok(id) = std::env::var("REWIRE_TEST_ROLLOUT") else {
            return;
        };
        let workspace =
            PathBuf::from(std::env::var_os("LOCALAPPDATA").unwrap()).join("Rewire/workspace");
        let mut reader = Tail::default();
        let home = codex_home().unwrap();
        eprintln!(
            "context sample: {:?}",
            UsageTail::default().poll(&home, &id, &workspace)
        );
        let Snapshot::Messages(rows) = reader.poll(&home, &id, &workspace) else {
            panic!("unavailable")
        };
        let calls = rows.iter().filter(|r| r.call_id().is_some()).count();
        let progress = rows.iter().filter(|r| r.kind == Kind::Commentary).count();
        let replies = rows.iter().filter(|r| r.kind == Kind::Reply).count();
        eprintln!(
            "rollout: {} visible messages, {calls} calls, {progress} notes, {replies} replies",
            rows.len()
        );
        assert!(calls > 0 && progress > 0 && replies > 0);
    }

    #[test]
    fn read_incremental_and_reject_incorrect_thread_and_workspace() {
        let home = std::env::temp_dir().join(format!("rewire-rollout-{}", uuid::Uuid::new_v4()));
        let dir = home.join("sessions/2026/12/24");
        fs::create_dir_all(&dir).unwrap();
        let path = dir.join(format!("rollout-2026-12-24T01-01-00-{ID}.jsonl"));
        let mut reader = Tail::default();
        let mut poll = || reader.poll(&home, ID, &home);
        assert_eq!(poll(), Snapshot::Missing);
        assert!(locate(&home, "../../etc/passwd").is_none());
        for (id, workspace) in [("wrong", home.clone()), (ID, home.join("other"))] {
            fs::write(
                &path,
                format!(
                    "{}\n",
                    json!({"type":"session_meta","payload":{"id":id,"cwd":workspace}})
                ),
            )
            .unwrap();
            assert_eq!(poll(), Snapshot::Unavailable);
        }
        let header = json!({"type":"session_meta","payload":{"id":ID,"cwd":home}});
        let msg = json!({"type":"event_msg","payload":{"type":"user_message","message":"继续"}});
        fs::write(&path, format!("{header}\nbroken\n{msg}\n")).unwrap();
        let first = poll();
        assert!(matches!(&first,Snapshot::Messages(rows) if rows.len()==1 && rows[0].text=="继续"));
        let mut file = fs::OpenOptions::new().append(true).open(&path).unwrap();
        let tail = format!(
            "{}\n",
            json!({"type":"event_msg","payload":{"type":"agent_message","message":"已回复"}})
        );
        let cut = tail.find('已').unwrap() + 1;
        file.write_all(&tail.as_bytes()[..cut]).unwrap();
        assert_eq!(poll(), first);
        file.write_all(&tail.as_bytes()[cut..]).unwrap();
        drop(file);
        let second = poll();
        assert!(
            matches!(&second,Snapshot::Messages(rows) if rows.len()==2 && rows[1].text=="已回复")
        );
        assert_eq!(poll(), second);
        fs::write(&path, format!("{header}\n")).unwrap();
        assert_eq!(poll(), Snapshot::Messages(vec![]));
        fs::remove_file(path).unwrap();
        for p in [
            &dir,
            dir.parent().unwrap(),
            dir.parent().unwrap().parent().unwrap(),
            &home.join("sessions"),
            &home,
        ] {
            fs::remove_dir(p).unwrap();
        }
    }
}
