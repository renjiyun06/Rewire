//! The Codex token meter only. This reader never supplies the Activity panel.
use serde_json::Value;
use std::{
    fs::{self, File},
    io::{self, BufRead, BufReader, Read, Seek, SeekFrom},
    path::{Path, PathBuf},
    time::SystemTime,
};

fn valid_id(id: &str) -> bool {
    id.len() == 36 && uuid::Uuid::try_parse(id).is_ok()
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

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;
    use std::io::Write;
    const ID: &str = "01a29999-1111-7777-9999-000000000099";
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
}
