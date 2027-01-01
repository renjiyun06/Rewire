//! The picker and directory listings only return metadata. A separate request
//! can preview or download one regular file under the same roots, without starting a turn.
mod download;
#[cfg(all(windows, feature = "desktop"))]
pub(crate) mod local;
pub(crate) mod preview;
mod regular;
use crate::wire::Wire;
pub(crate) use regular::read_regular;
use serde::Deserialize;
use serde_json::{Value, json};
use std::{
    collections::BinaryHeap,
    env, fs, io,
    path::{Component, Path, PathBuf},
    sync::mpsc::{SyncSender, sync_channel},
    thread,
};

const PAGE: usize = 64;
const DENIED: &str = "project-denied";
const MISSING: &str = "project-missing";
type Result<T> = std::result::Result<T, &'static str>;

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct Request {
    key: String,
    action: String,
    path: String,
    parts: Vec<String>,
    offset: usize,
}

// A single bounded reader per registration. A slow volume must never stall
// lease pickup, heartbeats, desktop synchronization or shutdown.
pub(crate) fn start(wire: Wire) -> SyncSender<Value> {
    let (tx, rx) = sync_channel(8);
    thread::spawn(move || {
        for data in rx {
            let Ok(req) = serde_json::from_value::<Request>(data) else {
                continue;
            };
            let allowed = roots(env::var_os("REWIRE_PROJECT_ROOTS").as_deref());
            let response = match browse(&req, &allowed) {
                Ok(page) => json!({"key":req.key, "page":page}),
                Err(error) => json!({"key":req.key, "error":error}),
            };
            let _ = wire.op("project-reply", response);
        }
    });
    tx
}

// The Windows drive mask belongs to the target agent's logon session.
// Never probe volumes just to render the picker (a network drive may be
// disconnected or a removable drive empty). Only list a drive on demand.
#[cfg(any(windows, test))]
fn drive_roots(mask: u32) -> Vec<PathBuf> {
    (b'A'..=b'Z')
        .filter(|letter| mask & (1 << (letter - b'A')) != 0)
        .map(|letter| PathBuf::from(format!("{}:\\", char::from(letter))))
        .collect()
}

// Re-evaluate defaults for every read so newly mounted drives appear on
// return to the picker. An explicit override, even empty, replaces them.
fn roots(configured: Option<&std::ffi::OsStr>) -> Vec<PathBuf> {
    let paths: Vec<PathBuf> = match configured {
        Some(value) => env::split_paths(value).collect(),
        #[cfg(windows)]
        None => {
            // SAFETY: GetLogicalDrives has no parameters. A zero mask on
            // failure grants no access.
            return drive_roots(unsafe {
                windows_sys::Win32::Storage::FileSystem::GetLogicalDrives()
            });
        }
        #[cfg(not(windows))]
        None => env::var_os("HOME").map(PathBuf::from).into_iter().collect(),
    };
    let mut allowed = vec![];
    for p in paths {
        if valid_root(&p) && !allowed.contains(&p) {
            allowed.push(p);
        }
    }
    allowed
}

pub(crate) fn component(s: &str) -> bool {
    if s.is_empty() || matches!(s, "." | "..") || s.chars().any(|c| c.is_control() || c == '/') {
        return false;
    }
    #[cfg(windows)]
    {
        // No drive-relative paths, streams, short device names, or Win32
        // trailing-dot/space aliases.
        if s.contains(['\\', ':', '?', '*', '"', '<', '>', '|']) || s.ends_with([' ', '.']) {
            return false;
        }
        let name = s
            .split('.')
            .next()
            .unwrap_or("")
            .trim_end()
            .to_ascii_uppercase();
        if matches!(
            name.as_str(),
            "CON" | "PRN" | "AUX" | "NUL" | "CONIN$" | "CONOUT$"
        ) || (name.starts_with("COM") || name.starts_with("LPT"))
            && name.chars().count() == 4
            && name.ends_with(|c: char| c.is_ascii_digit() || "¹²³".contains(c))
        {
            return false;
        }
    }
    matches!(Path::new(s).components().next(), Some(Component::Normal(_)))
}

pub(crate) fn valid_root(p: &Path) -> bool {
    if !p.is_absolute() || p.to_str().is_none_or(|s| s.len() > 4096) {
        return false;
    }
    p.components().all(|part| match part {
        Component::RootDir => true,
        Component::Normal(s) => s.to_str().is_some_and(component),
        #[cfg(windows)]
        Component::Prefix(pre) => matches!(pre.kind(), std::path::Prefix::Disk(_)),
        _ => false,
    })
}

fn io_reason(err: io::Error) -> &'static str {
    match err.kind() {
        io::ErrorKind::NotFound | io::ErrorKind::NotADirectory => MISSING,
        _ => DENIED,
    }
}

// Hold the directory open across enumeration. Each next name is resolved
// from a pinned directory, never via a previously checked symbolic link.
#[cfg(target_os = "linux")]
pub(crate) struct Directory(fs::File);
#[cfg(target_os = "linux")]
impl Directory {
    pub(crate) fn open(path: &Path) -> Result<Self> {
        use std::os::unix::fs::OpenOptionsExt;
        let open = |p: &Path, last: bool| {
            let flags = libc::O_DIRECTORY | libc::O_NOFOLLOW | if last { 0 } else { libc::O_PATH };
            fs::OpenOptions::new()
                .read(true)
                .custom_flags(flags)
                .open(p)
                .map_err(io_reason)
        };
        let mut parts = path
            .components()
            .filter_map(|c| {
                if let Component::Normal(s) = c {
                    Some(s)
                } else {
                    None
                }
            })
            .peekable();
        let mut dir = Self(open(Path::new("/"), parts.peek().is_none())?);
        while let Some(name) = parts.next() {
            dir = Self(open(&dir.path().join(name), parts.peek().is_none())?);
        }
        Ok(dir)
    }
    pub(crate) fn path(&self) -> PathBuf {
        use std::os::fd::AsRawFd;
        PathBuf::from(format!("/proc/self/fd/{}", self.0.as_raw_fd()))
    }
}

#[cfg(windows)]
pub(crate) struct Directory {
    path: PathBuf,
    _handles: Vec<fs::File>,
}
#[cfg(windows)]
impl Directory {
    pub(crate) fn open(path: &Path) -> Result<Self> {
        use std::os::windows::fs::{MetadataExt, OpenOptionsExt};
        use windows_sys::Win32::Storage::FileSystem::*;
        let mut current = PathBuf::new();
        let mut handles = Vec::new();
        for c in path.components() {
            current.push(c);
            if matches!(c, Component::Prefix(_)) {
                continue;
            }
            // Keep every ancestor pinned against rename or replacement.
            let f = fs::OpenOptions::new()
                .access_mode(FILE_READ_ATTRIBUTES)
                .share_mode(FILE_SHARE_READ | FILE_SHARE_WRITE)
                .custom_flags(FILE_FLAG_BACKUP_SEMANTICS | FILE_FLAG_OPEN_REPARSE_POINT)
                .open(&current)
                .map_err(io_reason)?;
            let m = f.metadata().map_err(io_reason)?;
            if !m.is_dir() || m.file_attributes() & FILE_ATTRIBUTE_REPARSE_POINT != 0 {
                return Err(DENIED);
            }
            handles.push(f);
        }
        Ok(Self {
            path: current,
            _handles: handles,
        })
    }
    pub(crate) fn path(&self) -> PathBuf {
        self.path.clone()
    }
}

fn kind(e: &fs::DirEntry) -> io::Result<u8> {
    #[cfg(windows)]
    {
        use std::os::windows::fs::MetadataExt;
        if e.metadata()?.file_attributes()
            & windows_sys::Win32::Storage::FileSystem::FILE_ATTRIBUTE_REPARSE_POINT
            != 0
        {
            return Ok(2);
        }
    }
    let ty = e.file_type()?;
    Ok(if ty.is_dir() {
        0
    } else if ty.is_file() {
        1
    } else {
        2
    })
}

fn project_path(root: &str, parts: &[String], allowed: &[PathBuf]) -> Result<PathBuf> {
    let path = Path::new(root);
    if parts.len() > 128 || !valid_root(path) || !allowed.iter().any(|r| path.starts_with(r)) {
        return Err(DENIED);
    }
    // Rebuild from components so redundant separators do not change the selection.
    let mut path: PathBuf = path.components().collect();
    for name in parts {
        if !component(name) {
            return Err(DENIED);
        }
        path.push(name);
    }
    if path.as_os_str().len() > 4096 {
        return Err(DENIED);
    }
    Ok(path)
}

fn browse(req: &Request, allowed: &[PathBuf]) -> Result<Value> {
    let picker = req.action == "pick";
    let check = req.action == "check";
    let reading = req.action == "read";
    let downloading = req.action == "download";
    if req.offset > 1_000_000
        || (!picker && !check && !reading && !downloading && req.action != "list")
        || (downloading && req.parts.is_empty())
        || (reading && (req.parts.is_empty() || req.offset != 0))
        || ((picker || check) && !req.parts.is_empty())
    {
        return Err(DENIED);
    }
    let mut page = json!({"path":"","parent":"","separator":std::path::MAIN_SEPARATOR_STR,
        "items":[],"next":null,"skipped":false});
    if picker && req.path.is_empty() {
        if allowed.is_empty() {
            return Err(DENIED);
        }
        page["items"] = json!(
            allowed
                .iter()
                .skip(req.offset)
                .take(PAGE)
                .map(|p| (p.to_str().unwrap(), "dir"))
                .collect::<Vec<_>>()
        );
        if allowed.len() > req.offset + PAGE {
            page["next"] = json!(req.offset + PAGE)
        }
        return Ok(page);
    }
    let path = project_path(&req.path, &req.parts, allowed)?;
    if reading || downloading {
        let parent = path.parent().ok_or(DENIED)?;
        let directory = Directory::open(parent)?;
        let name = req.parts.last().ok_or(DENIED)?;
        return if downloading {
            download::block(&directory, name, req.offset)
        } else {
            preview::render(&directory, name)
        };
    }
    let dir = Directory::open(&path)?;
    let entries = fs::read_dir(dir.path()).map_err(io_reason)?;
    if picker || check {
        page["path"] = json!(path);
        if let Some(parent) = path
            .parent()
            .filter(|p| allowed.iter().any(|r| p.starts_with(r)))
        {
            page["parent"] = json!(parent);
        }
    }
    if check {
        return Ok(page);
    }
    let mut ordered = BinaryHeap::new();
    let limit = req.offset + PAGE;
    let mut more = false;
    let mut skipped = false;
    for row in entries {
        let Ok(entry) = row else {
            skipped = true;
            continue;
        };
        let Ok(name) = entry.file_name().into_string() else {
            skipped = true;
            continue;
        };
        if !component(&name) || name.chars().count() > 255 {
            skipped = true;
            continue;
        }
        let Ok(rank) = kind(&entry) else {
            skipped = true;
            continue;
        };
        if picker && rank != 0 {
            continue;
        }
        ordered.push((rank, name.to_lowercase(), name));
        if ordered.len() > limit {
            ordered.pop();
            more = true;
        }
    }
    page["skipped"] = json!(skipped);
    page["items"] = json!(
        ordered
            .into_sorted_vec()
            .into_iter()
            .skip(req.offset)
            .map(|(rank, _, s)| (s, ["dir", "file", "link"][rank as usize]))
            .collect::<Vec<_>>()
    );
    if more {
        page["next"] = json!(limit)
    }
    Ok(page)
}

#[cfg(test)]
mod tests;
