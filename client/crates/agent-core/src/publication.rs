//! The producer of a turn may stage explicit deliverables in its own outbox.
//! Never accept a path, root, shell command, or session from a heartbeat.
use crate::{
    projects::{Directory, component, valid_root},
    wire::{Lease, REQUEST_TIMEOUT, Wire, transport_lost},
};
use rune_image::{ImageLimits, encode_png_rgba8, raster_rgba_contain};
use serde::Deserialize;
use serde_json::{Value, json};
use std::{
    fs::{File, OpenOptions},
    io::Read,
    path::{Path, PathBuf},
    sync::{
        Arc,
        atomic::{AtomicBool, Ordering},
    },
    thread,
};
use uuid::Uuid;

const LIMIT: usize = 8 * 1024 * 1024;
const CHUNK: usize = 192 * 1024;
const INVALID: &str = "file-unavailable";
type Result<T> = std::result::Result<T, &'static str>;

pub(crate) fn base() -> Option<String> {
    let root = std::env::current_dir().ok()?.join("rewire-out");
    if !valid_root(&root) {
        return None;
    }
    Some(format!("{}{}", root.to_str()?, std::path::MAIN_SEPARATOR))
}

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct Request {
    key: String,
    name: String,
}

fn uuid(s: &str) -> bool {
    Uuid::parse_str(s).is_ok_and(|v| v.to_string() == s)
}

fn staged(root: &Path, call: &str, name: &str) -> Result<Vec<u8>> {
    if !uuid(call)
        || !valid_root(root)
        || !component(name)
        || name.starts_with('.')
        || name.len() > 255
        || name.contains(['\\', ':'])
    {
        return Err(INVALID);
    }
    let dir = Directory::open(&root.join(call)).map_err(|_| INVALID)?;
    let path = dir.path().join(name);
    let mut opts = OpenOptions::new();
    opts.read(true);
    #[cfg(target_os = "linux")]
    {
        use std::os::unix::fs::OpenOptionsExt;
        opts.custom_flags(libc::O_NOFOLLOW | libc::O_NONBLOCK | libc::O_NOCTTY);
    }
    #[cfg(windows)]
    {
        use std::os::windows::fs::OpenOptionsExt;
        use windows_sys::Win32::Storage::FileSystem::*;
        opts.share_mode(FILE_SHARE_READ)
            .custom_flags(FILE_FLAG_OPEN_REPARSE_POINT);
    }
    let file = opts.open(path).map_err(|_| INVALID)?;
    let meta = file.metadata().map_err(|_| INVALID)?;
    if !meta.is_file() || !single_file(&file) {
        return Err(INVALID);
    }
    if !(1..=LIMIT as u64).contains(&meta.len()) {
        return Err("file-size");
    }
    let mut bytes = Vec::with_capacity(meta.len() as usize);
    (&file)
        .take(LIMIT as u64 + 1)
        .read_to_end(&mut bytes)
        .map_err(|_| INVALID)?;
    let after = file.metadata().map_err(|_| INVALID)?;
    if bytes.len() as u64 != meta.len()
        || meta.modified().ok() != after.modified().ok()
        || !single_file(&file)
    {
        return Err(INVALID);
    }
    Ok(bytes)
}

#[cfg(target_os = "linux")]
fn single_file(file: &File) -> bool {
    use std::os::unix::fs::MetadataExt;
    file.metadata().is_ok_and(|m| m.nlink() == 1)
}
#[cfg(windows)]
fn single_file(file: &File) -> bool {
    use std::os::windows::io::AsRawHandle;
    use windows_sys::Win32::Storage::FileSystem::*;
    // SAFETY: file owns a live handle. The API initializes info before success.
    unsafe {
        let mut info = std::mem::zeroed();
        GetFileInformationByHandle(file.as_raw_handle(), &mut info) != 0
            && info.nNumberOfLinks == 1
            && info.dwFileAttributes & FILE_ATTRIBUTE_REPARSE_POINT == 0
    }
}

fn thumbnail(bytes: &[u8]) -> Result<(&'static str, Vec<u8>)> {
    let mime = if bytes.starts_with(b"\x89PNG\r\n\x1a\n") {
        "image/png"
    } else if bytes.starts_with(b"\xff\xd8\xff") {
        "image/jpeg"
    } else if bytes.starts_with(b"RIFF") && bytes.get(8..12) == Some(b"WEBP") {
        "image/webp"
    } else {
        return Ok(("application/octet-stream", Vec::new()));
    };
    let limits = ImageLimits::new()
        .with_max_encoded_bytes(LIMIT as u64)
        .with_max_source_side(8192)
        .with_max_source_pixels(24_000_000)
        .with_max_source_alloc(96_000_000);
    let (w, h, rgba) = raster_rgba_contain(bytes, 560, 400, limits).map_err(|_| "invalid-image")?;
    let png = encode_png_rgba8(w, h, &rgba).map_err(|_| "invalid-image")?;
    Ok((mime, png))
}

fn upload(
    root: &Path,
    lease: &Lease,
    req: &Request,
    stop: &AtomicBool,
    mut send: impl FnMut(Value) -> anyhow::Result<Value>,
) -> Result<()> {
    let bytes = staged(root, &lease.call.id, &req.name)?;
    let (mime, mut bundle) = thumbnail(&bytes)?;
    let preview = bundle.len();
    bundle.extend_from_slice(&bytes);
    for (i, chunk) in bundle.chunks(CHUNK).enumerate() {
        if stop.load(Ordering::Acquire) {
            return Err("stopped");
        }
        let offset = i * CHUNK;
        let packet = json!({"key":req.key, "offset":offset, "size":bytes.len(),
            "previewSize":preview, "mime":mime, "data":rune_base64::STANDARD.encode(chunk)});
        let ack = send(packet).map_err(|_| "upload-failed")?;
        if ack["next"] != offset + chunk.len() {
            return Err("upload-failed");
        }
    }
    Ok(())
}

// One background worker per active turn, independent of the executor and polling.
// The relay repeats pending requests on heartbeats until acknowledged.
#[derive(Default)]
pub(crate) struct Uploads {
    active: Option<(String, Arc<AtomicBool>, thread::JoinHandle<()>)>,
}
impl Drop for Uploads {
    fn drop(&mut self) {
        if let Some((_, stop, _)) = &self.active {
            stop.store(true, Ordering::Release);
        }
    }
}
impl Uploads {
    pub(crate) fn observe(&mut self, reply: &Value, wire: &Wire, lease: &Lease) {
        let req = reply
            .get("publication")
            .and_then(|r| serde_json::from_value::<Request>(r.clone()).ok())
            .filter(|r| uuid(&r.key) && reply["pause"] != true);
        if let Some((key, stop, task)) = &self.active {
            if req.as_ref().is_none_or(|r| &r.key != key) {
                stop.store(true, Ordering::Release);
            }
            if !task.is_finished() {
                return;
            }
        }
        self.active = None;
        let Some(req) = req else { return };
        let Some(root) = base().map(PathBuf::from) else {
            return;
        };
        let key = req.key.clone();
        let wire = wire.clone();
        let lease = lease.clone();
        let flag = Arc::new(AtomicBool::new(false));
        let stop = flag.clone();
        if let Ok(handle) = thread::Builder::new()
            .name("rewire-reply-file".into())
            .spawn(move || {
                let send = |body| wire.lease_op(&lease, "reply-block", body, REQUEST_TIMEOUT);
                let result = upload(&root, &lease, &req, &stop, |packet| {
                    match send(packet.clone()) {
                        Err(e) if transport_lost(&e) && !stop.load(Ordering::Acquire) => {
                            send(packet)
                        }
                        r => r,
                    }
                });
                if let Err(code) = result
                    && !stop.load(Ordering::Acquire)
                {
                    let _ = send(json!({"key":req.key,"error":code}));
                }
            })
        {
            self.active = Some((key, flag, handle));
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn staged_files_are_bound_to_one_call() {
        let temp = std::env::temp_dir().join(Uuid::new_v4().to_string());
        let call = Uuid::new_v4().to_string();
        let dir = temp.join(&call);
        std::fs::create_dir_all(&dir).unwrap();
        let path = dir.join("测试.png");
        let logo = include_bytes!("../../../assets/rewire.png");
        std::fs::write(&path, logo).unwrap();
        let bytes = staged(&temp, &call, "测试.png").unwrap();
        assert_eq!(bytes, logo);
        let (mime, png) = thumbnail(&bytes).unwrap();
        assert_eq!(mime, "image/png");
        assert!(png.starts_with(b"\x89PNG"));
        assert!(thumbnail(b"\xff\xd8\xffBAD").is_err());
        assert_eq!(
            thumbnail(b"<svg>whatever").unwrap().0,
            "application/octet-stream"
        );
        for bad in [
            "../测试.png",
            "/tmp/test",
            r"C:\test",
            ".hidden",
            "a/b",
            r"..\file",
        ] {
            assert!(staged(&temp, &call, bad).is_err());
        }
        assert!(staged(&temp, "..", "测试.png").is_err());
        assert!(staged(&temp, &Uuid::new_v4().to_string(), "测试.png").is_err());
        #[cfg(unix)]
        {
            std::os::unix::fs::symlink(&path, dir.join("link")).unwrap();
            assert!(staged(&temp, &call, "link").is_err());
        }
        std::fs::hard_link(&path, dir.join("copy")).unwrap();
        assert!(staged(&temp, &call, "copy").is_err());
        std::fs::remove_dir_all(temp).unwrap();
    }
}
