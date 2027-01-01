//! A turn owns its sequence on its execution thread. The uploader never runs
//! on a heartbeat, activity observer or UI thread. Only projected rows leave
//! the node. The lease and executor thread identifiers are not journal keys.
use crate::wire::{Lease, Wire};
use serde_json::{Value, json};
use sha2::{Digest, Sha256};
use std::{
    cell::RefCell,
    fs,
    io::{self, Write},
    path::{Path, PathBuf},
    sync::{
        Arc,
        atomic::{AtomicBool, Ordering},
    },
    thread,
    time::{Duration, SystemTime, UNIX_EPOCH},
};
use uuid::Uuid;

thread_local! {static CURRENT: RefCell<Option<Pending>> = const { RefCell::new(None) };}
struct Pending {
    dir: PathBuf,
    next: u64,
    broken: bool,
}

fn directory(workspace: &Path, wire: &Wire) -> PathBuf {
    let endpoint = format!("{:x}", Sha256::digest(wire.journal_origin().as_bytes()));
    workspace
        .parent()
        .unwrap_or(workspace)
        .join("activity-outbox-v1")
        .join(endpoint)
}

fn put(dir: &Path, name: &str, bytes: &[u8]) -> io::Result<()> {
    let temp = dir.join(format!(".{name}.tmp"));
    let mut options = fs::OpenOptions::new();
    options.write(true).create_new(true);
    #[cfg(unix)]
    {
        use std::os::unix::fs::OpenOptionsExt;
        options.mode(0o600);
    }
    let mut out = options.open(&temp)?;
    out.write_all(bytes)?;
    out.sync_data()?;
    drop(out);
    fs::rename(temp, dir.join(name))
}
impl Pending {
    fn create(path: PathBuf, sid: &str, id: &str) -> io::Result<Self> {
        let mut dirs = fs::DirBuilder::new();
        #[cfg(unix)]
        {
            use std::os::unix::fs::DirBuilderExt;
            dirs.mode(0o700);
        }
        dirs.recursive(true).create(path.parent().unwrap())?;
        dirs.recursive(false).create(&path)?;
        put(
            &path,
            "source",
            &serde_json::to_vec(&json!({"id":sid,"call":id}))?,
        )?;
        Ok(Self {
            dir: path,
            next: 1,
            broken: false,
        })
    }
    fn push(&mut self, kind: &str, status: &str, title: &str, step: usize, duration: Option<u64>) {
        let now = SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .unwrap_or_default()
            .as_millis() as u64;
        let text = if self.broken {
            "节点写入失败，活动可能不完整".to_owned()
        } else {
            project_text(title)
        };
        let row = json!([
            self.next,
            now,
            if self.broken { "gap" } else { kind },
            status,
            text,
            step,
            duration
        ]);
        let name = format!("{:016}.json", self.next);
        if put(&self.dir, &name, &row.to_string().into_bytes()).is_err() {
            self.broken = true;
            let _ = fs::remove_file(self.dir.join(format!(".{name}.tmp")));
            return;
        }
        self.next += 1;
        if self.broken {
            self.broken = false;
            self.push(kind, status, title, step, duration);
        }
    }
}

// Only user-facing progress goes through this function, never model reasoning,
// original command arguments, file patches, raw tool responses or error dumps.
fn project_text(value: &str) -> String {
    let mut s = String::new();
    for line in value.lines() {
        if !s.is_empty() {
            s.push('\n')
        }
        let lower = line.to_ascii_lowercase();
        if [
            "authorization:",
            "bearer ",
            "token=",
            "api_key",
            "apikey",
            "password",
            "secret=",
            "sk-",
            "private key",
            "cookie:",
        ]
        .iter()
        .any(|needle| lower.contains(needle))
        {
            s.push_str("[敏感字段已省略]");
        } else {
            s.extend(line.chars().filter(|c| !c.is_control()).take(4096));
        }
        if s.len() >= 4096 {
            break;
        }
    }
    if s.len() > 4096 || value.len() > 4096 && s.len() >= 4096 {
        s.truncate(s.floor_char_boundary(4078));
        s.push_str("…[已截断]");
    }
    s
}

pub(crate) struct Turn;
impl Turn {
    pub fn open(workspace: &Path, wire: &Wire, lease: &Lease) -> Self {
        let value = lease
            .journal
            .as_ref()
            .filter(|s| Uuid::parse_str(s).is_ok() && s.len() == 36)
            .zip(lease.session_id.as_ref())
            .and_then(|(stream, sid)| {
                Pending::create(directory(workspace, wire).join(stream), sid, &lease.call.id).ok()
            });
        CURRENT.with(|p| p.replace(value));
        Self
    }
    pub fn finish(self, status: &str) {
        event("end", status, "执行器结束", 0, None);
        CURRENT.with(|p| p.replace(None));
    }
}
impl Drop for Turn {
    fn drop(&mut self) {
        CURRENT.with(|p| {
            if let Some(mut work) = p.take() {
                work.push("end", "stopped", "执行线程异常中断", 0, None)
            }
        });
    }
}
pub(crate) fn event(kind: &str, status: &str, text: &str, step: usize, duration: Option<u64>) {
    CURRENT.with(|p| {
        if let Some(p) = p.borrow_mut().as_mut() {
            p.push(kind, status, text, step, duration);
        }
    });
}

pub(crate) struct Sender(Arc<AtomicBool>);
impl Drop for Sender {
    fn drop(&mut self) {
        self.0.store(true, Ordering::Release);
    }
}
pub(crate) fn start(workspace: &Path, wire: &Wire) -> Sender {
    let stop = Arc::new(AtomicBool::new(false));
    let guard = Sender(stop.clone());
    if !wire.has_journal() {
        return guard;
    }
    let root = directory(workspace, wire);
    let wire = wire.clone();
    let _ = thread::Builder::new()
        .name("rewire-journal".into())
        .spawn(move || {
            while !stop.load(Ordering::Acquire) {
                let mut delay = 250;
                if let Ok(entries) = fs::read_dir(&root) {
                    for e in entries.flatten() {
                        if stop.load(Ordering::Acquire) {
                            return;
                        }
                        if !e.file_type().is_ok_and(|t| t.is_dir()) {
                            continue;
                        }
                        let name = e.file_name();
                        let Some(stream) = name.to_str().filter(|s| Uuid::parse_str(s).is_ok())
                        else {
                            continue;
                        };
                        let sent =
                            drain(&e.path(), stream, |data| wire.op("journal-send", data).ok());
                        match sent {
                            Ok(true) => delay = 25,
                            Err(_) => delay = 1500,
                            _ => {}
                        }
                    }
                }
                thread::sleep(Duration::from_millis(delay));
            }
        });
    guard
}
fn drain(dir: &Path, stream: &str, send: impl FnOnce(Value) -> Option<Value>) -> io::Result<bool> {
    let mut paths: Vec<_> = fs::read_dir(dir)?
        .flatten()
        .filter(|e| {
            e.file_type().is_ok_and(|f| f.is_file())
                && e.file_name()
                    .to_str()
                    .is_some_and(|n| n.ends_with(".json") && n.len() == 21)
        })
        .map(|e| e.path())
        .collect();
    if paths.is_empty() {
        return Ok(false);
    }
    paths.sort();
    paths.truncate(24);
    let source: Value = serde_json::from_slice(&fs::read(dir.join("source"))?)?;
    let mut data = json!({"id": source["id"], "call": source["call"]});
    let rows: Vec<Value> = paths
        .iter()
        .map(|p| Ok(serde_json::from_slice(&fs::read(p)?)?))
        .collect::<io::Result<_>>()?;
    let last = rows.last().unwrap();
    let tail = last[0].as_u64().unwrap_or(0);
    let closed = last[2] == "end";
    data["stream"] = json!(stream);
    data["rows"] = Value::Array(rows);
    let ack = send(data).ok_or_else(|| io::Error::other("未确认活动写入"))?;
    if ack["ok"] != true
        || ack["stream"] != stream
        || tail == 0
        || ack["ack"].as_u64().is_none_or(|seq| seq < tail)
    {
        return Err(io::Error::other("活动序号未确认"));
    }
    for file in paths {
        fs::remove_file(file)?;
    }
    if closed {
        fs::remove_file(dir.join("source"))?;
        fs::remove_dir(dir)?;
    }
    Ok(true)
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn journal_batches_keep_order_beyond_the_live_window() {
        let dir = std::env::temp_dir().join(Uuid::new_v4().to_string());
        let mut p = Pending::create(dir.clone(), "s", "c").unwrap();
        for i in 1..=515 {
            p.push("tool", "done", "读取配置", i, Some(10));
        }
        p.push("end", "done", "执行器结束", 0, None);
        let mut seen = 0;
        while dir.exists() {
            assert!(
                drain(&dir, "x", |data| {
                    let rows = data["rows"].as_array().unwrap();
                    assert!(!rows.is_empty() && rows.len() <= 24);
                    for row in rows {
                        seen += 1;
                        assert_eq!(row[0], seen);
                    }
                    Some(json!({"ok":true,"stream":"x","ack":seen}))
                })
                .unwrap()
            );
        }
        assert_eq!(seen, 516);
    }
    #[test]
    fn outbox_survives_lost_and_stale_receipts() {
        let dir = std::env::temp_dir().join(Uuid::new_v4().to_string());
        let mut p = Pending::create(dir.clone(), "s", "c").unwrap();
        p.push(
            "note",
            "done",
            "进度\nAuthorization: Bearer PRIVATE",
            1,
            None,
        );
        p.push("end", "done", "执行器结束", 0, None);
        assert!(
            drain(&dir, "x", |v| {
                assert!(!v.to_string().contains("PRIVATE"));
                None
            })
            .is_err()
        );
        assert!(drain(&dir, "x", |_| Some(json!({"ok":true,"stream":"x","ack":1}))).is_err());
        assert!(
            drain(&dir, "x", |_| Some(
                json!({"ok":false,"stream":"x","ack":2})
            ))
            .is_err()
        );
        assert!(
            drain(&dir, "x", |v| {
                assert_eq!(v["rows"][0][0], 1);
                assert_eq!(v["rows"][1][0], 2);
                Some(json!({"ok":true,"stream":"x","ack":2}))
            })
            .unwrap()
        );
        assert!(!dir.exists());
    }
}
